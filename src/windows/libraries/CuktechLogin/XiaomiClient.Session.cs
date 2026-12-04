using System.Globalization;
using System.Net;
using System.Text;
using System.Text.Json;

namespace CuktechLogin;

public sealed partial class XiaomiClient
{
    // ---------------------------------------------------------------- 会话持久化

    /// <summary>
    /// 保存登录会话（含 serviceToken，属敏感信息）。JSON 字段名与 Python 版 session.json 完全一致：
    /// <c>user_id, ssecurity, service_token, server, saved_at</c>。目录不存在会自动创建。
    /// </summary>
    public void SaveSession(string path)
    {
        ThrowIfDisposed();
        if (string.IsNullOrWhiteSpace(path))
        {
            throw new ArgumentException("路径不能为空", nameof(path));
        }

        var full = Path.GetFullPath(path);
        try
        {
            var dir = Path.GetDirectoryName(full);
            if (!string.IsNullOrEmpty(dir))
            {
                Directory.CreateDirectory(dir);
            }

            using var buffer = new MemoryStream();
            using (var writer = new Utf8JsonWriter(buffer, new JsonWriterOptions { Indented = true }))
            {
                writer.WriteStartObject();
                WriteSessionValue(writer, "user_id", _userId);
                writer.WriteString("ssecurity", _ssecurity ?? "");
                writer.WriteString("service_token", _serviceToken ?? "");
                writer.WriteString("server", _server);
                writer.WriteString("saved_at", IsoNow());
                writer.WriteEndObject();
            }

            // 原子替换，避免向导下一次启动读到半截文件
            var tmp = full + ".tmp";
            File.WriteAllBytes(tmp, buffer.ToArray());
            File.Move(tmp, full, overwrite: true);
            Emit($"登录会话已保存到 {full} (下次可直接复用, 免扫码)");
        }
        catch (Exception ex) when (ex is IOException or UnauthorizedAccessException or NotSupportedException)
        {
            Emit($"保存会话失败: {ex.Message}");
        }
    }

    /// <summary>userId 是数字时写成 JSON 数字（与 Python 版一致），否则写成字符串。</summary>
    private static void WriteSessionValue(Utf8JsonWriter writer, string name, string? value)
    {
        if (long.TryParse(value, NumberStyles.Integer, CultureInfo.InvariantCulture, out var number))
        {
            writer.WriteNumber(name, number);
        }
        else
        {
            writer.WriteString(name, value ?? "");
        }
    }

    private static string IsoNow()
    {
        var utc = DateTimeOffset.UtcNow;
        var fraction = utc.Microsecond > 0
            ? "." + utc.ToString("ffffff", CultureInfo.InvariantCulture)
            : "";
        return $"{utc.ToString("yyyy-MM-ddTHH:mm:ss", CultureInfo.InvariantCulture)}{fraction}+00:00";
    }

    /// <summary>
    /// 读回会话（对应 load_session）。兼容 Python 版的下划线字段名，也接受 userId/serviceToken 驼峰写法。
    /// 文件不存在或无效只记日志，不抛异常（由 <see cref="IsLoggedIn"/> 让调用方判断）。
    /// </summary>
    public void LoadSession(string path)
    {
        ThrowIfDisposed();
        if (string.IsNullOrWhiteSpace(path))
        {
            throw new ArgumentException("路径不能为空", nameof(path));
        }

        var full = Path.GetFullPath(path);
        if (!File.Exists(full))
        {
            Emit($"会话文件不存在: {full}");
            return;
        }

        Dictionary<string, string> data;
        try
        {
            var text = File.ReadAllText(full, Encoding.UTF8);
            using var doc = JsonDocument.Parse(text);
            if (doc.RootElement.ValueKind != JsonValueKind.Object)
            {
                Emit($"读取会话失败: 顶层不是 JSON 对象 ({full})");
                return;
            }

            data = FlattenObject(doc.RootElement);
        }
        catch (Exception ex) when (ex is IOException or JsonException or UnauthorizedAccessException)
        {
            Emit($"读取会话失败: {ex.Message}");
            return;
        }

        _userId = FirstNonEmpty(data, "user_id", "userId");
        _ssecurity = FirstNonEmpty(data, "ssecurity", "sessionId");
        _serviceToken = FirstNonEmpty(data, "service_token", "serviceToken");
        var server = FirstNonEmpty(data, "server", "region");
        if (server != null && Servers.ContainsKey(server))
        {
            _server = server;
        }

        _location = null; // location 是扫码当次的下发地址，不落盘

        var ok = IsLoggedIn;
        Emit($"复用已保存会话: {(ok ? "是" : "否")} (userId={_userId}, server={_server})");
        if (!ok)
        {
            LastError = "已保存会话无效 (user_id / ssecurity / service_token 不全)";
        }
    }

    private static string? FirstNonEmpty(Dictionary<string, string> data, params string[] names)
    {
        foreach (var name in names)
        {
            if (data.TryGetValue(name, out var value) && !string.IsNullOrEmpty(value))
            {
                return value;
            }
        }

        return null;
    }

    // ---------------------------------------------------------------- JSON / 小工具

    /// <summary>去掉 &amp;&amp;&amp;START&amp;&amp;&amp; 前缀后解析成 字段名 -&gt; 字符串（失败返回空字典，对应 to_json）。</summary>
    private static Dictionary<string, string> ParseFlatJson(string text)
    {
        var clean = (text ?? "").Replace("&&&START&&&", "").Replace("&&&END&&&", "").Trim();
        if (clean.Length == 0)
        {
            return new Dictionary<string, string>(StringComparer.Ordinal);
        }

        try
        {
            using var doc = JsonDocument.Parse(clean);
            return doc.RootElement.ValueKind == JsonValueKind.Object
                ? FlattenObject(doc.RootElement)
                : new Dictionary<string, string>(StringComparer.Ordinal);
        }
        catch (JsonException)
        {
            return new Dictionary<string, string>(StringComparer.Ordinal);
        }
    }

    private static Dictionary<string, string> FlattenObject(JsonElement obj)
    {
        var dict = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var prop in obj.EnumerateObject())
        {
            dict[prop.Name] = MiCrypto.ToFlatString(prop.Value);
        }

        return dict;
    }

    private static bool HasValue(string? value)
        => !string.IsNullOrEmpty(value) && value is not ("0" or "false");

    private static string GetString(JsonElement obj, string name)
    {
        if (obj.ValueKind != JsonValueKind.Object || !obj.TryGetProperty(name, out var value))
        {
            return "";
        }

        return MiCrypto.ToFlatString(value);
    }

    private static string GetRawOrNull(JsonElement obj, string name)
        => obj.ValueKind == JsonValueKind.Object && obj.TryGetProperty(name, out var value)
            ? value.GetRawText()
            : "null";

    private static bool IsCodeZero(JsonElement element)
        => element.ValueKind == JsonValueKind.Object
           && element.TryGetProperty("code", out var code)
           && ToInt(code) == 0;

    private static int? ToInt(JsonElement element) => element.ValueKind switch
    {
        JsonValueKind.Number => element.TryGetInt32(out var number) ? number : null,
        JsonValueKind.String => int.TryParse(element.GetString(), NumberStyles.Integer, CultureInfo.InvariantCulture, out var parsed)
            ? parsed
            : null,
        _ => null,
    };

    private static bool ToBool(JsonElement element) => element.ValueKind switch
    {
        JsonValueKind.True => true,
        JsonValueKind.Number => element.TryGetInt32(out var number) && number != 0,
        JsonValueKind.String => element.GetString() is "true" or "True" or "1",
        _ => false,
    };

    private static bool IsCuktech(JsonElement dev)
    {
        var hay = string.Join(" ",
            new[] { "model", "name", "did", "extra" }.Select(k => GetString(dev, k))).ToLowerInvariant();
        if (CuktechHints.Any(hint => hay.Contains(hint, StringComparison.Ordinal)))
        {
            return true;
        }

        foreach (var key in new[] { "pid", "productId", "product_id" })
        {
            if (GetString(dev, key) == TargetProductId.ToString(CultureInfo.InvariantCulture))
            {
                return true;
            }
        }

        return false;
    }

    private static bool LooksBle(JsonElement dev)
    {
        var hay = string.Join(" ",
            new[] { "model", "name", "extra" }.Select(k => GetString(dev, k))).ToLowerInvariant();
        return BleHints.Any(hint => hay.Contains(hint, StringComparison.Ordinal));
    }

    private static string Truncate(string text, int max)
        => string.IsNullOrEmpty(text) || text.Length <= max ? text ?? "" : text[..max] + "…";

    private static CancellationTokenSource CreateTimeout(TimeSpan timeout, CancellationToken ct)
    {
        var cts = CancellationTokenSource.CreateLinkedTokenSource(ct);
        cts.CancelAfter(timeout);
        return cts;
    }

    private static async Task DelaySafe(int milliseconds, CancellationToken ct)
    {
        try
        {
            await Task.Delay(milliseconds, ct).ConfigureAwait(false);
        }
        catch (OperationCanceledException)
        {
            // 取消由外层的 ct.ThrowIfCancellationRequested() 处理
        }
    }

    private void Emit(string message)
    {
        try
        {
            Log?.Invoke($"[{DateTime.Now:HH:mm:ss}] {message}");
        }
        catch
        {
            // 日志回调是 UI 代码，绝不能让它的异常打断登录流程
        }
    }

    private void ThrowIfDisposed() => ObjectDisposedException.ThrowIf(_disposed, this);

    /// <summary>释放三个 HttpClient（含 CookieContainer）。</summary>
    public void Dispose()
    {
        if (_disposed)
        {
            return;
        }

        _disposed = true;
        _loginHttp.Dispose();
        _locationHttp.Dispose();
        _apiHttp.Dispose();
    }

    /// <summary>collect_devices 中间态：原始 JSON + 预判的候选标记。</summary>
    private sealed class DeviceRaw
    {
        public required JsonElement Dev { get; init; }

        public required string Did { get; init; }

        public string? HomeId { get; init; }

        public bool IsCuktech { get; init; }

        public bool LooksBle { get; init; }
    }
}
