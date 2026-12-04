namespace CuktechTray;

internal sealed partial class TrayApp
{
    private sealed record DeviceSlot(DeviceProfile Profile, DeviceClient Client, PanelWindow Panel)
    {
        public bool Started { get; set; }
        public Task Stopping { get; set; } = Task.CompletedTask;
        public Native.RECT LastRect;
        public long SaveAt = -1;
        public Snapshot Snapshot => Started ? Client.Last : new();
    }

    private readonly Dictionary<DeviceProfile, DeviceSlot> _devices = new();
    private readonly Dictionary<string, Task> _retiring = new();
    private readonly TimerService _timers;
    private DeviceSlot? _focusedDevice;
    private DeviceSlot? _startingDevice;
    private long _startBy;

    private IEnumerable<DeviceSlot> ActiveDevices => _settings.Devices
        .Where(d => d.Enabled && _devices.ContainsKey(d)).Select(d => _devices[d]);
    private DeviceSlot? PrimaryDevice => _focusedDevice is { } d && IsActive(d) ? d : ActiveDevices.FirstOrDefault();
    private bool IsActive(DeviceSlot d) => !_quitting && d.Profile.Enabled && _devices.ContainsKey(d.Profile);

    private DeviceSlot GetDevice(DeviceProfile profile)
    {
        if (_devices.TryGetValue(profile, out var existing)) return existing;
        var client = new DeviceClient(_settings, _ui, profile);
        var panel = new PanelWindow(client, _settings, _ui, profile);
        var device = new DeviceSlot(profile, client, panel);
        _devices.Add(profile, device);
        panel.RestorePinned(profile.PanelPinned);
        panel.SetAlwaysOnTop(profile.PanelAlwaysOnTop);
        panel.Focused += () => { if (IsActive(device)) _focusedDevice = device; };
        panel.PinChanged += () =>
        {
            profile.PanelPinned = panel.Pinned;
            if (panel.Pinned && panel.Visible) RememberPosition(device);
            else _settings.Save();
        };
        panel.OpenTimer = () => OpenTimer(profile);
        panel.OpenMenu = port =>
        {
            if (IsActive(device) && Native.GetCursorPos(out var pt))
                NativeMenu.Show(panel.Handle, port is int index ? PortTimerItems(device, index) : DeviceItems(profile), pt.X, pt.Y);
        };
        client.Updated += _ => { if (IsActive(device)) UpdateTray(); };
        return device;
    }

    private void TickDevices(long now)
    {
        foreach (var pair in _retiring.Where(pair => pair.Value.IsCompleted).ToArray())
            _retiring.Remove(pair.Key);
        if (_startingDevice is { } starting &&
            (!starting.Started || starting.Client.IsReady || now >= _startBy))
            _startingDevice = null;

        foreach (var d in ActiveDevices)
        {
            if (_startingDevice is null && !d.Started && d.Stopping.IsCompleted && !_retiring.ContainsKey(d.Profile.Id))
            {
                d.Client.Start();
                d.Started = true;
                _startingDevice = d;
                _startBy = now + 6000;
            }

            if (!d.Panel.Pinned || !d.Panel.Visible) continue;
            var rect = d.Panel.ScreenRect();
            if (rect.Left != d.LastRect.Left || rect.Top != d.LastRect.Top)
            {
                d.LastRect = rect;
                d.SaveAt = now + 1200;
            }
            if (d.SaveAt >= 0 && now >= d.SaveAt) RememberPosition(d);
        }
    }

    private void RememberPosition(DeviceSlot d)
    {
        d.LastRect = d.Panel.ScreenRect();
        d.Profile.PanelX = d.LastRect.Left;
        d.Profile.PanelY = d.LastRect.Top;
        d.SaveAt = -1;
        _settings.Save();
    }

    private void StopDevice(DeviceSlot d, bool skipOccurrence = true)
    {
        _timers.Stop(d.Profile, skipOccurrence);
        if (!d.Started) return;
        d.Started = false;
        d.Stopping = d.Client.StopAsync();
    }

    private void ReconnectDevice(DeviceSlot d)
    {
        if (!IsActive(d)) return;
        StopDevice(d);
        UpdateTray();
    }

    private void ToggleDevice(DeviceProfile profile)
    {
        if (!_settings.Devices.Contains(profile)) return;
        profile.Enabled = !profile.Enabled;
        if (!_settings.SaveDevices())
        {
            profile.Enabled = !profile.Enabled;
            MessageBox("保存设备状态失败。", Native.MB_OK | Native.MB_ICONWARNING);
            return;
        }
        if (profile.Enabled && profile.IsComplete)
        {
            var d = GetDevice(profile);
            if (d.Panel.Pinned) ShowDevicePanel(d, false, select: false);
        }
        else if (_devices.TryGetValue(profile, out var d))
        {
            if (d.SaveAt >= 0) RememberPosition(d);
            StopDevice(d);
            if (_focusedDevice == d) _focusedDevice = null;
            d.Panel.HideNow("disabled", force: true);
        }
        UpdateTray();
    }

    private void RenameDevice(DeviceProfile profile)
    {
        if (_modalOpen || !_settings.Devices.Contains(profile)) return;
        _modalOpen = true;
        try
        {
            if (NumberWindow.AskName(profile) is not { } name || !_settings.Devices.Contains(profile)) return;
            string old = profile.Name;
            profile.Name = name;
            if (!_settings.Save())
            {
                profile.Name = old;
                MessageBox("保存设备名称失败。", Native.MB_OK | Native.MB_ICONWARNING);
                return;
            }
            _devices.GetValueOrDefault(profile)?.Panel.Invalidate();
            UpdateTray();
        }
        finally { _modalOpen = false; }
    }

    private void ForgetDevice(DeviceProfile profile)
    {
        if (Native.MessageBoxW(Hwnd, "忘记「" + profile.DisplayName + "」及它的本机定时？",
            "忘记设备", Native.MB_YESNO | Native.MB_ICONQUESTION) != Native.IDYES) return;
        int index = _settings.Devices.IndexOf(profile);
        if (index < 0) return;
        _settings.Devices.RemoveAt(index);
        if (!_settings.SaveDevices())
        {
            _settings.Devices.Insert(index, profile);
            MessageBox("保存设备列表失败，未忘记这台设备。", Native.MB_OK | Native.MB_ICONWARNING);
            return;
        }
        if (_devices.Remove(profile, out var d))
        {
            StopDevice(d, skipOccurrence: false);
            if (!d.Stopping.IsCompleted) _retiring[profile.Id] = d.Stopping;
            if (_focusedDevice == d) _focusedDevice = null;
            if (_startupPanel == d.Panel) _startupPanel = null;
            d.Panel.Dispose();
        }
        UpdateTray();
    }

    private void ShowDevicePanel(DeviceSlot d, bool atCursor, PanelWindow.Tab? tab = null, bool select = true)
    {
        if (!IsActive(d)) return;
        if (select) _focusedDevice = d;
        var panel = d.Panel;
        if (tab is { } wanted) panel.SetTab(wanted);
        panel.AutoHideAfterMs = 0;
        if (panel.Pinned && d.Profile.PanelX != int.MinValue)
        {
            panel.ShowAtClamped(d.Profile.PanelX, d.Profile.PanelY);
        }
        else
        {
            var wa = WorkArea();
            int index = _settings.Devices.IndexOf(d.Profile);
            var anchor = new Native.POINT(wa.Right - index * 36, wa.Bottom - index * 20);
            if (atCursor && !panel.Pinned) Native.GetCursorPos(out anchor);
            panel.ShowNear(anchor);
        }
        if (panel.Pinned && (panel.ScreenRect().Left != d.Profile.PanelX || panel.ScreenRect().Top != d.Profile.PanelY))
            RememberPosition(d);
    }

    private void ResetPanelPosition(DeviceSlot d)
    {
        d.Profile.PanelX = int.MinValue;
        d.Profile.PanelY = int.MinValue;
        if (d.Panel.Pinned) ShowDevicePanel(d, false);
        else _settings.Save();
    }

    private MenuEntry[] PortTimerItems(DeviceSlot d, int port)
    {
        string name = Snapshot.PortNames[port];
        bool ready = d.Client.IsReady;
        var countdown = new[] { 15, 30, 60, 120, 0 }.Select(minutes => new MenuEntry
        {
            Text = minutes == 0 ? "取消设备内倒计时" : minutes + " 分钟后断电",
            Enabled = ready,
            Click = () => SetPortCountdown(d, port, minutes),
        }).ToArray();
        return new[]
        {
            MenuEntry.Dim(d.Profile.DisplayName + " · " + name),
            MenuEntry.WithSub("设备内倒计时（电脑关闭也有效）", countdown),
            MenuEntry.Item("电脑定时关闭 " + name + "…", () => OpenTimer(d.Profile, port)),
        };
    }

    private async void SetPortCountdown(DeviceSlot d, int port, int minutes)
    {
        if (!IsActive(d)) return;
        var result = await d.Client.SetCountdownAsync(port, minutes).ConfigureAwait(false);
        _ui.Post(_ =>
        {
            if (!IsActive(d)) return;
            string target = d.Profile.DisplayName + " · " + Snapshot.PortNames[port];
            string detail = result.Ok ? (minutes == 0 ? "已取消倒计时" : minutes + " 分钟后断电") : result.Error;
            _tray.ShowBalloon("设备内倒计时", target + "：" + detail);
        }, null);
    }

    private void OpenTimer(DeviceProfile profile, int port = -1)
    {
        if (_modalOpen || !_settings.Devices.Contains(profile)) return;
        _modalOpen = true;
        try
        {
            using var window = new TimerWindow(profile, port, rule =>
            {
                if (!_settings.Devices.Contains(profile) || !profile.Enabled) return false;
                profile.Timers.Add(rule);
                if (_settings.Save()) return true;
                profile.Timers.Remove(rule);
                MessageBox("保存电脑定时失败。", Native.MB_OK | Native.MB_ICONWARNING);
                return false;
            }, rule => CancelTimer(profile, rule));
            window.ShowModal();
        }
        finally { _modalOpen = false; }
    }

    private void CancelTimer(DeviceProfile profile, TimerRule rule)
    {
        if (Native.MessageBoxW(Hwnd, profile.DisplayName + " · " + rule.WhenLabel + " · " + rule.WhatLabel,
                "取消电脑定时？", Native.MB_YESNO | Native.MB_ICONQUESTION) != Native.IDYES) return;
        if (!_timers.Cancel(profile, rule))
            MessageBox("取消电脑定时失败。", Native.MB_OK | Native.MB_ICONWARNING);
    }
}
