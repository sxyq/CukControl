using System.Globalization;
using System.Net;
using System.Text;
using System.Text.Json;

namespace CuktechLogin;

public sealed partial class XiaomiClient
{
    // ---------------------------------------------------------------- 第一步: 申请二维码

    /// <summary>
    /// 申请扫码登录二维码（GET https://account.xiaomi.com/longPolling/loginUrl，sid=xiaomiio）。
    /// </summary>
    /// <exception cref="XiaomiLoginException">HTTP 非 200 / 响应缺 qr、lp / 超时 / 网络错误。</exception>
    public async Task<QrTicket> RequestQrAsync(CancellationToken ct = default)
    {
        ThrowIfDisposed();
        LastError = null;

        var url = BuildQrRequestUrl();
        Emit($"申请二维码: GET {url}");

        using var cts = CreateTimeout(TimeSpan.FromSeconds(30), ct);
        HttpStatusCode status;
        string body;
        try
        {
            using var resp = await _loginHttp.GetAsync(url, HttpCompletionOption.ResponseContentRead, cts.Token)
                .ConfigureAwait(false);
            status = resp.StatusCode;
            body = await resp.Content.ReadAsStringAsync(ct).ConfigureAwait(false);
        }
        catch (OperationCanceledException) when (!ct.IsCancellationRequested)
        {
            throw new XiaomiLoginException("申请二维码失败: 请求超时 (30s)");
        }
        catch (HttpRequestException ex)
        {
            throw new XiaomiLoginException($"申请二维码失败: {ex.Message}", ex);
        }

        if (status != HttpStatusCode.OK)
        {
            throw new XiaomiLoginException($"申请二维码失败: HTTP {(int)status}");
        }

        var data = ParseFlatJson(body);
        LastQrResponseFields = data;

        if (!data.ContainsKey("qr") || !data.ContainsKey("lp"))
        {
            throw new XiaomiLoginException($"申请二维码失败: 响应缺少 qr/lp: {Truncate(body, 300)}");
        }

        var ttl = ParseTtl(data.GetValueOrDefault("timeout"));
        var ticket = new QrTicket
        {
            QrImageUrl = data["qr"],
            PollUrl = data["lp"],
            LoginUrl = data.GetValueOrDefault("loginUrl") ?? "",
            Ttl = ttl,
        };

        Emit($"二维码已申请: 有效期 {ttl.TotalSeconds:F0}s, 图片 URL {ticket.QrImageUrl.Length} 字符, "
             + $"lp {ticket.PollUrl.Length} 字符, 响应字段 [{string.Join(", ", data.Keys)}]");
        return ticket;
    }

    /// <summary>timeout 字段归一化（毫秒 -&gt; 秒，夹取到 30..300 秒），对应 request_qr 尾部几行。</summary>
    private static TimeSpan ParseTtl(string? raw)
    {
        var seconds = 300.0;
        if (!string.IsNullOrEmpty(raw)
            && double.TryParse(raw, NumberStyles.Float, CultureInfo.InvariantCulture, out var parsed)
            && parsed > 0)
        {
            seconds = parsed;
        }

        if (seconds > 1000) // 毫秒 -> 秒
        {
            seconds /= 1000.0;
        }

        seconds = Math.Max(30.0, Math.Min(seconds, 300.0));
        return TimeSpan.FromSeconds(seconds);
    }

    // ---------------------------------------------------------------- 二维码图片

    /// <summary>下载二维码 PNG（<paramref name="t"/> 的 QrImageUrl）。返回原始字节，由调用方落盘/显示。</summary>
    /// <exception cref="XiaomiLoginException">HTTP 非 200 / 空图片 / 超时 / 网络错误。</exception>
    public async Task<byte[]> DownloadQrAsync(QrTicket t, CancellationToken ct = default)
    {
        ThrowIfDisposed();
        ArgumentNullException.ThrowIfNull(t);
        if (string.IsNullOrEmpty(t.QrImageUrl))
        {
            throw new XiaomiLoginException("下载二维码失败: QrImageUrl 为空");
        }

        using var cts = CreateTimeout(TimeSpan.FromSeconds(30), ct);
        HttpResponseMessage resp;
        try
        {
            resp = await _loginHttp.GetAsync(t.QrImageUrl, HttpCompletionOption.ResponseContentRead, cts.Token)
                .ConfigureAwait(false);
        }
        catch (OperationCanceledException) when (!ct.IsCancellationRequested)
        {
            throw new XiaomiLoginException("下载二维码失败: 请求超时 (30s)");
        }
        catch (HttpRequestException ex)
        {
            throw new XiaomiLoginException($"下载二维码失败: {ex.Message}", ex);
        }

        using (resp)
        {
            if (resp.StatusCode != HttpStatusCode.OK)
            {
                throw new XiaomiLoginException($"下载二维码失败: HTTP {(int)resp.StatusCode}");
            }

            var blob = await resp.Content.ReadAsByteArrayAsync(ct).ConfigureAwait(false);
            if (blob.Length == 0)
            {
                throw new XiaomiLoginException("下载二维码失败: 二维码图片为空");
            }

            Emit($"二维码已下载: {blob.Length} bytes ({DetectImageKind(blob)})");
            return blob;
        }
    }

    private static string DetectImageKind(byte[] blob)
    {
        if (blob.Length >= 8
            && blob[0] == 0x89 && blob[1] == 0x50 && blob[2] == 0x4E && blob[3] == 0x47
            && blob[4] == 0x0D && blob[5] == 0x0A && blob[6] == 0x1A && blob[7] == 0x0A)
        {
            return "png";
        }

        return blob.Length >= 2 && blob[0] == 0xFF && blob[1] == 0xD8 ? "jpeg" : "unknown";
    }

    // ---------------------------------------------------------------- 第二步: 长轮询 + 换 serviceToken

    private enum PollState
    {
        Scanned,
        Pending,
        Expired,
    }
}
