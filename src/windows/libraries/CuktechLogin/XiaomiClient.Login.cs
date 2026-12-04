using System.Globalization;
using System.Net;
using System.Text;
using System.Text.Json;

namespace CuktechLogin;

public sealed partial class XiaomiClient
{

    /// <summary>
    /// 长轮询 <paramref name="t"/> 的 lp URL，直到扫码成功（返回 true，并且内部已换好 serviceToken，
    /// <see cref="IsLoggedIn"/> 变 true）或二维码过期（返回 false，需要重新申请）。
    ///
    /// 超时策略照抄参考实现：单次请求 40s（连接 10s 内含在 40s 内），pending 间隔 1s，
    /// 网络错误间隔 2s；HTTP 非 200 视为二维码过期。
    /// </summary>
    /// <exception cref="OperationCanceledException">调用方取消。</exception>
    public async Task<bool> PollUntilScannedAsync(QrTicket t, CancellationToken ct = default)
    {
        ThrowIfDisposed();
        ArgumentNullException.ThrowIfNull(t);
        LastError = null;

        if (string.IsNullOrEmpty(t.PollUrl))
        {
            LastError = "二维码缺少 lp 轮询地址";
            Emit($"轮询失败: {LastError}");
            return false;
        }

        var deadline = DateTimeOffset.UtcNow + t.Ttl;
        Emit($"二维码生效中 (有效期 {t.Ttl.TotalSeconds:F0}s), 等待扫码...");

        while (DateTimeOffset.UtcNow < deadline)
        {
            ct.ThrowIfCancellationRequested();

            var (state, data) = await PollOnceAsync(t.PollUrl, ct).ConfigureAwait(false);
            switch (state)
            {
                case PollState.Scanned:
                    Emit("扫码成功!");
                    return await FinishLoginAsync(data!, ct).ConfigureAwait(false);
                case PollState.Expired:
                    Emit("二维码已过期, 需要重新申请");
                    LastError = "二维码已过期";
                    return false;
                default:
                    break;
            }
        }

        Emit("等待扫码超时 (二维码已过期)");
        LastError = "等待扫码超时 (二维码已过期)";
        return false;
    }

    /// <summary>单次轮询，对应 poll_once（第 292-313 行）。</summary>
    private async Task<(PollState State, Dictionary<string, string>? Data)> PollOnceAsync(
        string lpUrl, CancellationToken ct)
    {
        using var cts = CreateTimeout(TimeSpan.FromSeconds(40), ct);
        HttpResponseMessage resp;
        try
        {
            resp = await _loginHttp.GetAsync(lpUrl, HttpCompletionOption.ResponseContentRead, cts.Token)
                .ConfigureAwait(false);
        }
        catch (OperationCanceledException) when (!ct.IsCancellationRequested)
        {
            // Python: requests Timeout -> ("pending", None)，不 sleep，直接下一轮
            Emit("轮询等待超时 (40s), 继续等待");
            return (PollState.Pending, null);
        }
        catch (Exception ex) when (ex is HttpRequestException or IOException)
        {
            Emit($"轮询网络错误: {ex.Message}");
            await DelaySafe(2000, ct).ConfigureAwait(false);
            return (PollState.Pending, null);
        }

        using (resp)
        {
            if (resp.StatusCode != HttpStatusCode.OK)
            {
                Emit($"轮询返回 HTTP {(int)resp.StatusCode}, 视为二维码过期");
                return (PollState.Expired, null);
            }

            string body;
            try
            {
                body = await resp.Content.ReadAsStringAsync(ct).ConfigureAwait(false);
            }
            catch (Exception ex) when (ex is HttpRequestException or IOException)
            {
                Emit($"轮询响应读取失败: {ex.Message}");
                await DelaySafe(2000, ct).ConfigureAwait(false);
                return (PollState.Pending, null);
            }

            var data = ParseFlatJson(body);
            if (HasValue(data.GetValueOrDefault("ssecurity")) || HasValue(data.GetValueOrDefault("userId")))
            {
                return (PollState.Scanned, data);
            }

            if (HasValue(data.GetValueOrDefault("code")))
            {
                Emit($"轮询响应 code={data["code"]} (继续等待)");
            }

            await DelaySafe(1000, ct).ConfigureAwait(false);
            return (PollState.Pending, null);
        }
    }

    /// <summary>
    /// 扫码成功后收尾：跟随 location 换 serviceToken（第 316-346 行）。
    /// serviceToken 取不到时按 最终响应 cookie -> CookieContainer serviceToken -> yetAnotherServiceToken 顺序回退。
    /// </summary>
    private async Task<bool> FinishLoginAsync(Dictionary<string, string> data, CancellationToken ct)
    {
        _userId = data.GetValueOrDefault("userId");
        _ssecurity = data.GetValueOrDefault("ssecurity");
        _location = data.GetValueOrDefault("location");

        if (string.IsNullOrEmpty(_ssecurity))
        {
            Emit("扫码结果缺少 ssecurity");
            LastError = "扫码结果缺少 ssecurity";
            return false;
        }

        _serviceToken = null;

        if (!string.IsNullOrEmpty(_location))
        {
            try
            {
                var (status, serviceToken) = await FollowLocationAsync(_location!, ct).ConfigureAwait(false);
                Emit($"location 跟随完成: HTTP {(int)status}");
                _serviceToken = string.IsNullOrEmpty(serviceToken) ? null : serviceToken;
            }
            catch (OperationCanceledException) when (!ct.IsCancellationRequested)
            {
                Emit("location 跟随超时 (30s)");
            }
            catch (Exception ex) when (ex is HttpRequestException or IOException or UriFormatException)
            {
                Emit($"location 跟随失败: {ex.Message}");
            }
        }
        else
        {
            Emit("扫码结果无 location, 直接使用已有 cookie");
        }

        _serviceToken ??= FindCookie("serviceToken");
        if (string.IsNullOrEmpty(_serviceToken))
        {
            // 少数情况下 serviceToken 落在 yetAnotherServiceToken
            _serviceToken = FindCookie("yetAnotherServiceToken");
        }

        if (string.IsNullOrEmpty(_serviceToken))
        {
            Emit("无法获取 serviceToken (cookie 中不存在)");
            LastError = "无法获取 serviceToken (cookie 中不存在)";
            return false;
        }

        Emit($"已拿到 serviceToken (userId={_userId})");
        return true;
    }

    /// <summary>
    /// 手工跟随 location 的 302（最多 10 跳），返回最终状态码与最终响应的 serviceToken。
    /// 每一跳的 Set-Cookie 由 CookieContainer 自动累积（等价 requests 的 session 行为）。
    /// </summary>
    private async Task<(HttpStatusCode Status, string? ServiceToken)> FollowLocationAsync(
        string location, CancellationToken ct)
    {
        var current = new Uri(location);
        using var cts = CreateTimeout(TimeSpan.FromSeconds(30), ct);

        for (var hop = 0; hop < 10; hop++)
        {
            using var req = new HttpRequestMessage(HttpMethod.Get, current);
            req.Headers.TryAddWithoutValidation("User-Agent", _agent);
            req.Headers.TryAddWithoutValidation("Content-Type", "application/x-www-form-urlencoded");

            using var resp = await _locationHttp
                .SendAsync(req, HttpCompletionOption.ResponseHeadersRead, cts.Token)
                .ConfigureAwait(false);

            var setCookies = ReadSetCookies(resp);
            var isRedirect = (int)resp.StatusCode is >= 300 and < 400;
            if (isRedirect && resp.Headers.Location is { } next)
            {
                var target = next.IsAbsoluteUri ? next : new Uri(current, next);
                Emit($"location 重定向 -> {target.GetLeftPart(UriPartial.Path)}");
                current = target;
                continue;
            }

            setCookies.TryGetValue("serviceToken", out var serviceToken);
            return (resp.StatusCode, serviceToken);
        }

        Emit("location 重定向次数过多 (>10)");
        return (HttpStatusCode.TooManyRequests, null);
    }

    /// <summary>解析一次响应的 Set-Cookie（每个头一个 cookie，取 name=value 部分）。</summary>
    private static Dictionary<string, string> ReadSetCookies(HttpResponseMessage resp)
    {
        var result = new Dictionary<string, string>(StringComparer.Ordinal);
        if (!resp.Headers.TryGetValues("Set-Cookie", out var values))
        {
            return result;
        }

        foreach (var raw in values)
        {
            var semi = raw.IndexOf(';');
            var pair = semi < 0 ? raw : raw[..semi];
            var eq = pair.IndexOf('=');
            if (eq <= 0)
            {
                continue;
            }

            var name = pair[..eq].Trim();
            var value = pair[(eq + 1)..].Trim();
            if (name.Length > 0)
            {
                result[name] = value;
            }
        }

        return result;
    }

    private string? FindCookie(string name)
    {
        foreach (Cookie cookie in _cookies.GetAllCookies())
        {
            if (string.Equals(cookie.Name, name, StringComparison.Ordinal) && !string.IsNullOrEmpty(cookie.Value))
            {
                return cookie.Value;
            }
        }

        return null;
    }

    // ---------------------------------------------------------------- 第三步: 云 API

    /// <summary>
    /// 调一次云 API（第 349-395 行）。返回解密后的 JSON；任何失败都返回 null 并记日志，不抛异常。
    /// </summary>
    private async Task<JsonElement?> CallApiAsync(string region, string path, string dataJson, CancellationToken ct)
    {
        if (string.IsNullOrEmpty(_ssecurity))
        {
            Emit("尚未登录, 无法调用云 API");
            return null;
        }

        var apiName = path[(path.LastIndexOf('/') + 1)..];
        var url = Servers[region] + path;
        var nonce = MiCrypto.GenerateNonce(DateTimeOffset.UtcNow.ToUnixTimeMilliseconds());
        var sn = MiCrypto.SignedNonce(_ssecurity, nonce);
        var fields = MiCrypto.GenerateEncParams(
            url, "POST", sn, nonce, new[] { new KeyValuePair<string, string>("data", dataJson) }, _ssecurity);

        var query = string.Join("&", fields.Select(kv =>
            Uri.EscapeDataString(kv.Key) + "=" + Uri.EscapeDataString(kv.Value)));

        using var req = new HttpRequestMessage(HttpMethod.Post, url + "?" + query);
        req.Headers.TryAddWithoutValidation("Accept-Encoding", "identity");
        req.Headers.TryAddWithoutValidation("User-Agent", _agent);
        // 注意：头部名就是小米的拼写错误 protocal（不是 protocol），照抄参考实现，别"修正"
        req.Headers.TryAddWithoutValidation("x-xiaomi-protocal-flag-cli", "PROTOCAL-HTTP2");
        req.Headers.TryAddWithoutValidation("MIOT-ENCRYPT-ALGORITHM", "ENCRYPT-RC4");
        req.Headers.TryAddWithoutValidation("Cookie", BuildCookieHeader());

        var content = new ByteArrayContent(Array.Empty<byte>());
        content.Headers.TryAddWithoutValidation("Content-Type", "application/x-www-form-urlencoded");
        req.Content = content;

        using var cts = CreateTimeout(TimeSpan.FromSeconds(40), ct);
        HttpResponseMessage resp;
        try
        {
            resp = await _apiHttp.SendAsync(req, HttpCompletionOption.ResponseContentRead, cts.Token)
                .ConfigureAwait(false);
        }
        catch (OperationCanceledException) when (!ct.IsCancellationRequested)
        {
            Emit($"API {apiName} 请求超时 (40s)");
            return null;
        }
        catch (Exception ex) when (ex is HttpRequestException or IOException)
        {
            Emit($"API 请求异常 {apiName}: {ex.Message}");
            return null;
        }

        using (resp)
        {
            string body;
            try
            {
                body = await resp.Content.ReadAsStringAsync(ct).ConfigureAwait(false);
            }
            catch (Exception ex) when (ex is HttpRequestException or IOException)
            {
                Emit($"API 响应读取失败 {apiName}: {ex.Message}");
                return null;
            }

            if (resp.StatusCode != HttpStatusCode.OK)
            {
                Emit($"API {apiName} -> HTTP {(int)resp.StatusCode}");
                return null;
            }

            string decoded;
            try
            {
                decoded = MiCrypto.DecryptRc4(MiCrypto.SignedNonce(_ssecurity, nonce), body);
            }
            catch (Exception ex) when (ex is FormatException or ArgumentException)
            {
                Emit($"API 响应解密失败 {apiName}: {ex.Message}");
                return null;
            }

            try
            {
                using var doc = JsonDocument.Parse(decoded);
                return doc.RootElement.Clone();
            }
            catch (JsonException)
            {
                Emit($"API {apiName} 返回非 JSON: {Truncate(decoded, 200)}");
                return null;
            }
        }
    }

    /// <summary>参考实现里 requests 侧 cookie 全集（第 359-368 行），顺序也照抄。</summary>
    private string BuildCookieHeader()
        => $"userId={_userId}; yetAnotherServiceToken={_serviceToken}; serviceToken={_serviceToken}; "
           + "locale=en_GB; timezone=GMT+08:00; is_daylight=0; dst_offset=0; channel=MI_APP_STORE";

}
