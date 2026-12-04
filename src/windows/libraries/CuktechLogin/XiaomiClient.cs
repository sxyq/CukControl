using System.Globalization;
using System.Net;
using System.Text;
using System.Text.Json;

namespace CuktechLogin;

/// <summary>
/// 小米云扫码登录客户端 —— C# 移植自 <c>tools/token-fetch/fetch_token.py</c>（741 行，已在本机跑通）。
///
/// 典型流程（首次使用向导）：
/// <code>
/// using var client = new XiaomiClient("cn");
/// client.Log += Console.WriteLine;
/// var qr = await client.RequestQrAsync(ct);              // 申请二维码
/// var png = await client.DownloadQrAsync(qr, ct);        // 显示给用户扫
/// if (await client.PollUntilScannedAsync(qr, ct))        // 长轮询 + 换 serviceToken
/// {
///     client.SaveSession(sessionPath);                   // 可选: 下次免扫码
///     var devices = await client.GetDevicesAsync(ct);    // 探测区域 + 拉全部家庭设备
///     var cuktech = devices.FirstOrDefault(d => d.IsCuktech &amp;&amp; d.TokenHex.Length == 24);
/// }
/// </code>
///
/// 线程安全：单实例只应由一个 UI 线程顺序调用（内部有可变登录状态）。
/// 网络异常：除 <see cref="RequestQrAsync"/> / <see cref="DownloadQrAsync"/> 会抛
/// <see cref="XiaomiLoginException"/> 外，其余方法都不抛网络异常，失败信息写进 <see cref="LastError"/> 与 <see cref="Log"/>。
/// </summary>
public sealed partial class XiaomiClient : IDisposable
{
    /// <summary>小米扫码登录入口（对应 LOGIN_URL）。</summary>
    private const string LoginEndpoint = "https://account.xiaomi.com/longPolling/loginUrl";

    /// <summary>0x660E CUKTECH 10 号 Ultra 的 productId。</summary>
    private const int TargetProductId = 26126;

    private static readonly string[] CuktechHints = { "cuktech", "酷态科" };
    private static readonly string[] BleHints = { "blt", "ble", "mesh", "bluetooth" };

    /// <summary>pick_region 的探测顺序：cn 优先，其余按参考实现的 SERVERS 顺序。</summary>
    private static readonly string[] RegionOrder = { "cn", "de", "us", "ru", "tw", "sg", "in", "i2" };

    private static readonly Dictionary<string, string> Servers = new(StringComparer.Ordinal)
    {
        ["cn"] = "https://api.io.mi.com/app",
        ["de"] = "https://de.api.io.mi.com/app",
        ["us"] = "https://us.api.io.mi.com/app",
        ["ru"] = "https://ru.api.io.mi.com/app",
        ["tw"] = "https://tw.api.io.mi.com/app",
        ["sg"] = "https://sg.api.io.mi.com/app",
        ["in"] = "https://in.api.io.mi.com/app",
        ["i2"] = "https://i2.api.io.mi.com/app",
    };

    /// <summary>
    /// gethome 的 data 参数，逐字节对齐 Python：
    /// <c>json.dumps({"fg": True, "fetch_share": True, "fetch_share_dev": True, "limit": 300, "app_ver": 7})</c>
    /// 的默认分隔符是 ", " 与 ": "，这里原样保留（服务端解析 JSON，空白无关，但保持等价便于核对）。
    /// </summary>
    private const string HomeRoomData =
        "{\"fg\": true, \"fetch_share\": true, \"fetch_share_dev\": true, \"limit\": 300, \"app_ver\": 7}";

    private readonly CookieContainer _cookies = new();
    private readonly HttpClient _loginHttp;    // 登录流程：UseCookies + AllowAutoRedirect（照抄参考实现的 requests.Session）
    private readonly HttpClient _locationHttp; // location 跟随：手工逐跳，才能拿到每一跳的 Set-Cookie
    private readonly HttpClient _apiHttp;      // 云 API：手工拼 Cookie 头（对应 requests 的 cookies= 参数）
    private readonly string _agent;
    private string _server;
    private string? _ssecurity;
    private string? _serviceToken;
    private string? _userId;
    private string? _location;
    private bool _disposed;

    /// <summary>创建客户端。<paramref name="server"/> 默认 cn，取值见 <see cref="Server"/>。</summary>
    /// <exception cref="ArgumentException">区域名未知。</exception>
    public XiaomiClient(string server = "cn")
    {
        if (string.IsNullOrEmpty(server) || !Servers.ContainsKey(server))
        {
            throw new ArgumentException(
                $"未知区域: {server ?? "<null>"}（可用: {string.Join(", ", RegionOrder)}）", nameof(server));
        }

        _server = server;
        _agent = MiCrypto.GenerateAgent();
        DeviceId = MiCrypto.GenerateDeviceId();

        var loginHandler = new HttpClientHandler
        {
            UseCookies = true,
            CookieContainer = _cookies,
            AllowAutoRedirect = true,
        };
        _loginHttp = new HttpClient(loginHandler) { Timeout = Timeout.InfiniteTimeSpan };

        // AllowAutoRedirect=false：location 那一跳要逐跳抓 Set-Cookie，否则中间跳转的
        // serviceToken 会被 .NET 吞掉（requests 是 session 级累积，语义不同）。
        var locationHandler = new HttpClientHandler
        {
            UseCookies = true,
            CookieContainer = _cookies,
            AllowAutoRedirect = false,
        };
        _locationHttp = new HttpClient(locationHandler) { Timeout = Timeout.InfiniteTimeSpan };

        // 云 API 的 Cookie 全集由参考实现显式给出，走独立 handler 避免容器里的陈旧 cookie 混进来。
        var apiHandler = new HttpClientHandler
        {
            UseCookies = false,
            AllowAutoRedirect = false,
            AutomaticDecompression = DecompressionMethods.None,
        };
        _apiHttp = new HttpClient(apiHandler) { Timeout = Timeout.InfiniteTimeSpan };
    }

    /// <summary>进度日志（向导界面直接显示）。内容不含 token / ssecurity / serviceToken。</summary>
    public event Action<string>? Log;

    /// <summary>是否已拿到 userId + ssecurity + serviceToken（可直接调 <see cref="GetDevicesAsync"/>）。</summary>
    public bool IsLoggedIn
        => !string.IsNullOrEmpty(_ssecurity) && !string.IsNullOrEmpty(_serviceToken) && !string.IsNullOrEmpty(_userId);

    /// <summary>小米账号 userId（登录或 <see cref="LoadSession"/> 后可用）。</summary>
    public string? UserId => _userId;

    /// <summary>当前/已探测到的区域名（cn/de/us/ru/tw/sg/in/i2）。</summary>
    public string Server => _server;

    /// <summary>随机设备标识（参考实现同样生成，本流程未使用，保留以便以后上报/风控对齐）。</summary>
    public string DeviceId { get; }

    /// <summary>最近一次失败的简要原因（成功时为 null）。</summary>
    public string? LastError { get; private set; }

    /// <summary>最近一次申请二维码时服务端返回的字段（原始值，诊断用；由调用方决定打印哪些）。</summary>
    public IReadOnlyDictionary<string, string>? LastQrResponseFields { get; private set; }

    /// <summary>
    /// 构造申请二维码的完整 URL（参数照抄参考实现 request_qr，第 246-276 行）。
    ///
    /// 注意 <c>qs</c> 的值本身就带 %3F/%3D 转义，而 requests 会对参数值再编码一次，
    /// 实测线上就是双编码 <c>qs=%253Fsid%253Dxiaomiio%2526_json%253Dtrue</c>，
    /// 这里保持一致（否则服务端拿不到 sid）。公开出来是为了让 DevCheck 能打印完整请求 URL。
    /// </summary>
    public string BuildQrRequestUrl()
    {
        var sb = new StringBuilder(LoginEndpoint);
        AppendQuery(sb, "_qrsize", "480", first: true);
        AppendQuery(sb, "qs", "%3Fsid%3Dxiaomiio%26_json%3Dtrue");
        AppendQuery(sb, "callback", "https://sts.api.io.mi.com/sts");
        AppendQuery(sb, "_hasLogo", "false");
        AppendQuery(sb, "sid", "xiaomiio");
        AppendQuery(sb, "serviceParam", "");
        AppendQuery(sb, "_locale", "en_GB");
        AppendQuery(sb, "_dc", DateTimeOffset.UtcNow.ToUnixTimeMilliseconds().ToString(CultureInfo.InvariantCulture));
        return sb.ToString();
    }

    private static void AppendQuery(StringBuilder sb, string name, string value, bool first = false)
    {
        sb.Append(first ? '?' : '&');
        sb.Append(Uri.EscapeDataString(name)).Append('=').Append(Uri.EscapeDataString(value));
    }

}
