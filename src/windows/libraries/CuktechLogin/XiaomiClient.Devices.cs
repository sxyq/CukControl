using System.Globalization;
using System.Net;
using System.Text;
using System.Text.Json;

namespace CuktechLogin;

public sealed partial class XiaomiClient
{
    // ---------------------------------------------------------------- 第四步: 区域探测 + 设备列表

    /// <summary>
    /// 探测可用区域并拉取账号下全部家庭的设备（第 415-463 行）。
    /// 返回的列表按「酷态科且取到 token → 酷态科 → 有序 token → 名字」排序，第一台通常就是目标设备。
    /// 任何失败返回空列表并写 <see cref="LastError"/>，不抛网络异常。
    /// </summary>
    /// <exception cref="OperationCanceledException">调用方取消。</exception>
    public async Task<IReadOnlyList<MiDevice>> GetDevicesAsync(CancellationToken ct = default)
    {
        ThrowIfDisposed();
        LastError = null;

        if (string.IsNullOrEmpty(_ssecurity))
        {
            LastError = "未登录 (ssecurity 缺失)";
            Emit($"拉取设备失败: {LastError}");
            return Array.Empty<MiDevice>();
        }

        if (string.IsNullOrEmpty(_serviceToken) && !await EnsureServiceTokenAsync(ct).ConfigureAwait(false))
        {
            return Array.Empty<MiDevice>();
        }

        var (region, homes) = await PickRegionAsync(ct).ConfigureAwait(false);
        if (region == null || homes == null)
        {
            LastError = "所有区域 gethome 均失败, 无法列出设备";
            Emit(LastError);
            return Array.Empty<MiDevice>();
        }

        var raws = await CollectDevicesAsync(region, homes.Value, ct).ConfigureAwait(false);
        Emit($"总计拉取到 {raws.Count} 台设备");

        // 与 Python 版一致：先处理疑似酷态科/BLE 设备，尽快拿到目标 token
        var priority = raws.Where(r => r.IsCuktech || r.LooksBle).ToList();
        var rest = raws.Where(r => !r.IsCuktech && !r.LooksBle).ToList();
        Emit($"优先探测 {priority.Count} 台 (酷态科/BLE 候选), 其余 {rest.Count} 台随后补全");

        var devices = new List<MiDevice>(raws.Count);
        foreach (var raw in priority.Concat(rest))
        {
            devices.Add(await BuildDeviceAsync(raw, region, ct).ConfigureAwait(false));
        }

        return devices
            .OrderBy(d => d.IsCuktech ? 0 : 1)
            .ThenBy(d => string.IsNullOrEmpty(d.TokenHex) ? 1 : 0)
            .ThenBy(d => d.Name, StringComparer.OrdinalIgnoreCase)
            .ToList();
    }

    /// <summary>ssecurity 在但 serviceToken 丢了（例如手工 LoadSession 了半截）时，用 location 再换一次。</summary>
    private async Task<bool> EnsureServiceTokenAsync(CancellationToken ct)
    {
        if (!string.IsNullOrEmpty(_serviceToken))
        {
            return true;
        }

        if (string.IsNullOrEmpty(_location))
        {
            LastError = "serviceToken 缺失且无 location, 无法补取 (请重新扫码)";
            Emit($"拉取设备失败: {LastError}");
            return false;
        }

        Emit("serviceToken 缺失, 重新跟随 location 获取");
        try
        {
            var (status, serviceToken) = await FollowLocationAsync(_location!, ct).ConfigureAwait(false);
            Emit($"location 跟随完成: HTTP {(int)status}");
            _serviceToken = string.IsNullOrEmpty(serviceToken)
                ? FindCookie("serviceToken") ?? FindCookie("yetAnotherServiceToken")
                : serviceToken;
        }
        catch (OperationCanceledException) when (!ct.IsCancellationRequested)
        {
            Emit("location 跟随超时 (30s)");
        }
        catch (Exception ex) when (ex is HttpRequestException or IOException or UriFormatException)
        {
            Emit($"location 跟随失败: {ex.Message}");
        }

        if (string.IsNullOrEmpty(_serviceToken))
        {
            LastError = "无法获取 serviceToken";
            Emit($"拉取设备失败: {LastError}");
            return false;
        }

        return true;
    }

    /// <summary>pick_region：先 cn，失败依次回落到其它区域，判定条件是 gethome 的 code == 0。</summary>
    private async Task<(string? Region, JsonElement? Homes)> PickRegionAsync(CancellationToken ct)
    {
        foreach (var region in RegionOrder)
        {
            var res = await CallApiAsync(region, "/v2/homeroom/gethome", HomeRoomData, ct).ConfigureAwait(false);
            if (res is { } homes && IsCodeZero(homes))
            {
                Emit($"使用区域: {region}");
                _server = region;
                return (region, res);
            }

            Emit($"区域 {region} 不可用: {Truncate(res?.GetRawText() ?? "无响应", 160)}");
        }

        return (null, null);
    }

    /// <summary>collect_devices：拿 homelist，逐个 home 调 home_device_list，按 did 去重。</summary>
    private async Task<List<DeviceRaw>> CollectDevicesAsync(string region, JsonElement homes, CancellationToken ct)
    {
        var list = new List<DeviceRaw>();
        var seen = new HashSet<string>(StringComparer.Ordinal);
        var homeList = new List<JsonElement>();

        if (homes.ValueKind == JsonValueKind.Object
            && homes.TryGetProperty("result", out var result)
            && result.ValueKind == JsonValueKind.Object
            && result.TryGetProperty("homelist", out var homelist)
            && homelist.ValueKind == JsonValueKind.Array)
        {
            foreach (var home in homelist.EnumerateArray())
            {
                homeList.Add(home.Clone());
            }
        }

        Emit($"家庭数量: {homeList.Count}");

        foreach (var home in homeList)
        {
            var homeId = GetString(home, "id");
            var homeName = GetString(home, "name");
            var owner = GetString(home, "uid");

            // json.dumps({"home_owner": ..., "home_id": ..., "limit": 200,
            //             "get_split_device": True, "support_smart_home": True})
            var payload = "{\"home_owner\": " + MiCrypto.JsonToken(HasValue(owner) ? owner : _userId)
                          + ", \"home_id\": " + GetRawOrNull(home, "id")
                          + ", \"limit\": 200, \"get_split_device\": true, \"support_smart_home\": true}";

            var res = await CallApiAsync(region, "/v2/home/home_device_list", payload, ct).ConfigureAwait(false);
            if (res == null || !IsCodeZero(res.Value))
            {
                Emit($"home_device_list 失败 home={homeId}: {Truncate(res?.GetRawText() ?? "无响应", 200)}");
                continue;
            }

            var devList = ExtractDeviceList(res.Value);
            Emit($"家庭 {homeId} ({homeName}): {devList.Count} 台设备");

            foreach (var dev in devList)
            {
                var did = GetString(dev, "did");
                if (did.Length > 0 && !seen.Add(did))
                {
                    continue;
                }

                list.Add(new DeviceRaw
                {
                    Dev = dev,
                    Did = did,
                    HomeId = homeId,
                    IsCuktech = IsCuktech(dev),
                    LooksBle = LooksBle(dev),
                });
            }
        }

        return list;
    }

    /// <summary>result.device_info 或 result.list。</summary>
    private static List<JsonElement> ExtractDeviceList(JsonElement res)
    {
        var devices = new List<JsonElement>();
        if (!res.TryGetProperty("result", out var result) || result.ValueKind != JsonValueKind.Object)
        {
            return devices;
        }

        foreach (var key in new[] { "device_info", "list" })
        {
            if (result.TryGetProperty(key, out var arr) && arr.ValueKind == JsonValueKind.Array)
            {
                foreach (var dev in arr.EnumerateArray())
                {
                    devices.Add(dev.Clone());
                }

                break;
            }
        }

        return devices;
    }

    /// <summary>组装一台设备：token 优先取设备列表的 token 字段，缺失时（酷态科/BLE 候选）再问 blt_get_beaconkey。</summary>
    private async Task<MiDevice> BuildDeviceAsync(DeviceRaw raw, string region, CancellationToken ct)
    {
        var dev = raw.Dev;
        var name = GetString(dev, "name");
        var model = GetString(dev, "model");

        var tokenHex = "";
        var tokenSource = "";
        var listed = MiCrypto.KeyToHex(GetString(dev, "token"));
        if (listed is { Length: 24 })
        {
            tokenHex = listed;
            tokenSource = "device_list_token";
        }
        else if (raw.IsCuktech || raw.LooksBle)
        {
            var best = await FetchBeaconKeyTokenAsync(region, raw.Did, ct).ConfigureAwait(false);
            if (best is { Length: 24 })
            {
                tokenHex = best;
                tokenSource = "blt_get_beaconkey";
            }
        }

        var device = new MiDevice
        {
            Did = raw.Did,
            Name = name,
            Model = model,
            Mac = GetString(dev, "mac"),
            TokenHex = tokenHex,
            TokenSource = tokenSource,
            IsCuktech = raw.IsCuktech,
            IsOnline = dev.ValueKind == JsonValueKind.Object
                       && dev.TryGetProperty("isOnline", out var online)
                       && ToBool(online),
        };

        if (tokenHex.Length == 24)
        {
            // 参考实现会把 token 明文打出来；向导日志不打印密钥本身，只报来源与字节数
            Emit($"token OK: {name} | {model} | {raw.Did} -> 12 字节 (来源={tokenSource})");
        }
        else if (raw.IsCuktech || raw.LooksBle)
        {
            Emit($"token 无: {name} | {model} | {raw.Did} (blt_get_beaconkey 无 12 字节字段)");
        }
        else
        {
            Emit($"token 无: {name} | {model} | {raw.Did} (非酷态科/BLE 候选, 未探测)");
        }

        return device;
    }

    /// <summary>
    /// blt_get_beaconkey（第 466-479 行）。返回 12 字节候选的 hex；注意该接口的 beaconkey 本身是
    /// 24 字节（仅 MiBeacon 广播解密），绝不能当认证 token 用 —— 这里只认 12 字节字段。
    /// </summary>
    private async Task<string?> FetchBeaconKeyTokenAsync(string region, string did, CancellationToken ct)
    {
        // json.dumps({"did": did, "pdid": 1})
        var payload = "{\"did\": " + MiCrypto.JsonQuote(did) + ", \"pdid\": 1}";
        var res = await CallApiAsync(region, "/v2/device/blt_get_beaconkey", payload, ct).ConfigureAwait(false);
        if (res == null)
        {
            return null;
        }

        if (!IsCodeZero(res.Value))
        {
            Emit($"blt_get_beaconkey code={GetString(res.Value, "code")} {GetString(res.Value, "message")} [{did}]");
            return null;
        }

        if (!res.Value.TryGetProperty("result", out var inner) || inner.ValueKind != JsonValueKind.Object)
        {
            Emit($"blt_get_beaconkey 返回无 result [{did}]");
            return null;
        }

        var (candidates, best) = MiCrypto.ParseFields(inner);
        var summary = string.Join(", ", candidates.Select(kv => $"{kv.Key}:{kv.Value.Bytes}B"));
        // 参考实现把整个 result 明文打出来；这里只打字段名与字节数，避免日志泄露密钥
        Emit($"blt_get_beaconkey [{did}] 字段: {(summary.Length == 0 ? "无" : summary)}");
        return best?.Hex;
    }

}
