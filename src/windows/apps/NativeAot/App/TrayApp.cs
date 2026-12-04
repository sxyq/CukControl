using Microsoft.Win32;

namespace CuktechTray;

/// <summary>
/// 托盘常驻主体（NativeAOT 版）：图标只是一枚状态徽标，左键开面板，右键功能菜单。
/// 实时功率交给任务栏那块数字（--taskbar）和悬停提示，托盘图标不再画数字。
///
/// 自己就是一个隐藏窗口 —— 托盘图标的回调消息、定时器、锁屏通知都发到它身上，
/// 这样不需要 WinForms 的 ApplicationContext，也不需要任何可见窗口。
/// </summary>
internal sealed partial class TrayApp : WinBase
{
    private const string RunKeyPath = @"Software\Microsoft\Windows\CurrentVersion\Run";
    private const string RunValueName = "CuktechTray";
    private static readonly UIntPtr TimerId = new(1);

    /// <summary>已连接：图标底色用面板那套绿，跟通知/状态胶囊一个色系。</summary>
    private static readonly Color ColorOn = Color.FromArgb(26, 138, 86);
    /// <summary>未连接 / 未配置：灰。</summary>
    private static readonly Color ColorOff = Color.FromArgb(94, 99, 106);

    private readonly Settings _settings;
    private readonly UiDispatcher _ui;
    private readonly TrayIcon _tray;

    private TaskbarWindow? _widget;
    private WizardWindow? _wizard;
    private long _wizardAt = -1;
    private Icon? _icon;
    private string _iconKey = string.Empty;
    private string _tip = string.Empty;
    private string _statusOverride = string.Empty;
    private DateTime _statusOverrideUntil = DateTime.MinValue;

    private long _controlAt = -1;
    private long _updateAt = -1;
    private string _newVersion = string.Empty;
    private bool _checking;
    private long _releaseAt = -1;
    private PanelWindow? _startupPanel;
    private bool _showPending;
    private bool _quitting;
    private bool _updating;

    public TrayApp(Settings settings, ShowOnStart showOnStart, UiDispatcher ui, bool openControl = false)
    {
        _settings = settings;
        _ui = ui;

        // 宿主窗口：不可见，只用来收托盘回调 / 定时器 / 锁屏消息
        CreateWin(0, 0, Native.WS_EX_TOOLWINDOW, Native.WS_POPUP, IntPtr.Zero, "shell");
        if (!IsValid) throw new InvalidOperationException("托盘宿主窗口建不起来");
        _ui.Attach(Hwnd, Native.WM_APP_POST);

        // 任务栏里那一小块实时功率
        if (settings.TaskbarWidget) _widget = new TaskbarWindow(settings, () => ShowPanel(true));

        _tray = new TrayIcon(Hwnd, 1, Native.WM_TRAYICON);
        _icon = WattIcon.Create(ColorOff);
        _iconKey = "off";
        _tray.Add(_icon, "酷态科 10 号 Ultra");
        _timers = new TimerService(settings, (title, body) => _tray.ShowBalloon(title, body));
        foreach (var device in settings.Devices.Where(d => d.Enabled && d.IsComplete))
            GetDevice(device);
        UpdateTray();

        // 只在「蹲托盘、不弹面板」的启动方式下介绍一次自己的位置，免得第一次用的人找不到图标
        if (showOnStart == ShowOnStart.None && !settings.ShowedTrayTip)
        {
            settings.ShowedTrayTip = true;
            settings.Save();
            _tray.ShowBalloon("酷态科功率常驻在这里", "左键点这个图标看实时功率，右键有更多设置。");
        }

        if (!settings.Devices.Any(d => d.IsComplete))
        {
            _statusOverride = "未配置：还没扫码配对";
            _statusOverrideUntil = DateTime.MaxValue;
            // 构造函数里还不能弹窗（消息循环没跑起来，窗口画不出来），
            // 交给定时器等 800ms 再开向导；这会儿托盘图标已经在了，用户不会两眼一抹黑。
            _wizardAt = Environment.TickCount64 + 800;
        }

        // 锁屏 / 解锁：把「谁在最上面」这件事重新摆正一次
        Native.WTSRegisterSessionNotification(Hwnd, 0 /* NOTIFY_FOR_THIS_SESSION */);

        // --control：启动后直接把面板翻到控制页
        if (openControl) _controlAt = Environment.TickCount64 + 500;

        // 默认每次启动查一遍新版。等 8 秒再查：先让蓝牙连上，别跟握手抢网络和 CPU
        if (settings.CheckUpdatesOnStart) _updateAt = Environment.TickCount64 + 8000;

        // 启动后是否主动弹一下面板
        if (showOnStart != ShowOnStart.None || ActiveDevices.Any(d => d.Panel.Pinned))
            _showAt = Environment.TickCount64 + 700;
        _showOnStart = showOnStart;

        Native.SetTimer(Hwnd, TimerId, 100, IntPtr.Zero);
    }

    private ShowOnStart _showOnStart = ShowOnStart.None;
    private long _showAt = -1;

    protected override void Paint(Graphics g) { }

    protected override void OnWake()
    {
        _ui.Drain();
        if (_showPending)
        {
            _showPending = false;
            ShowPanel(false);
        }
    }

    /// <summary>别的实例（用户又双击了一次 exe）请求把面板弹出来。</summary>
    public void RequestShow()
    {
        _showPending = true;
        Native.PostMessageW(Hwnd, Native.WM_APP_POST, IntPtr.Zero, IntPtr.Zero);
    }

    protected override bool OnAppMessage(uint msg, IntPtr wParam, IntPtr lParam)
    {
        if (msg != Native.WM_TRAYICON) return false;

        // NOTIFYICON_VERSION_4：低 16 位是鼠标事件，高 16 位是图标 ID
        uint evt = (uint)(lParam.ToInt64() & 0xFFFF);
        switch (evt)
        {
            case Native.WM_LBUTTONUP:
            case Native.NIN_SELECT:
            case Native.NIN_KEYSELECT:
                TogglePanel();
                return true;
            case Native.WM_RBUTTONUP:
            case Native.WM_CONTEXTMENU:
                ShowTrayMenu();
                return true;
        }
        return true;
    }

    protected override void OnSessionChange(int reason)
    {
        if (reason is Native.WTS_SESSION_LOCK or Native.WTS_CONSOLE_DISCONNECT or Native.WTS_REMOTE_DISCONNECT)
            foreach (var device in _devices.Values) device.Panel.OnSessionLocked();
    }

    protected override void OnTimer(int id)
    {
        if (id != 1 || _quitting) return;
        long now = Environment.TickCount64;
        try
        {
            TickDevices(now);
            _timers.Tick(d => _devices.GetValueOrDefault(d)?.Client);

            if (_controlAt >= 0 && now >= _controlAt)
            {
                _controlAt = -1;
                ShowPanel(true, PanelWindow.Tab.Control);
            }

            if (_showAt >= 0 && now >= _showAt)
            {
                _showAt = -1;
                StartupShow();
            }

            if (_wizardAt >= 0 && now >= _wizardAt)
            {
                _wizardAt = -1;
                ShowWizard();
            }

            if (_updateAt >= 0 && now >= _updateAt)
            {
                _updateAt = -1;
                RunUpdateCheck(false);
            }

            if (_startupPanel is { } panel && now >= _releaseAt)
            {
                _startupPanel = null;
                panel.SuppressAutoHide = false;
                if (panel.Visible && !panel.Pinned && !panel.IsForeground && !panel.ContainsCursor())
                    panel.HideNow("startup-timeout");
            }
        }
        catch (Exception ex)
        {
            LogSink.Write("[tray] tick: " + ex.Message);
        }
    }

    private void StartupShow()
    {
        LogSink.Write("[panel] startup tick mode=" + _showOnStart);
        var current = PrimaryDevice;
        if (current is null) return;
        foreach (var device in ActiveDevices)
            if (device.Panel.Pinned) ShowDevicePanel(device, false, select: false);
        var panel = current.Panel;
        if (panel.Pinned || _showOnStart == ShowOnStart.None) return;

        if (_showOnStart == ShowOnStart.Center)
        {
            // 开发用：屏幕中央弹出并且不自动收起，方便截图核对排版
            var wa = WorkArea();
            panel.RestorePinned(true);
            panel.SuppressAutoHide = true;
            panel.ShowNear(new Native.POINT(wa.Left + wa.Width / 2, wa.Top + wa.Height / 2 + panel.ScreenRect().Height));
            return;
        }

        // 正常启动：锚在工作区右下角。先临时关掉「失焦自动收起」——
        // 启动瞬间窗口没有前台输入权，很容易刚显示就被抢焦点收掉。
        panel.SuppressAutoHide = true;
        ShowDevicePanel(current, false);
        _startupPanel = panel;
        _releaseAt = Environment.TickCount64 + 12000;
    }

    private static Native.RECT WorkArea()
    {
        var mi = new Native.MONITORINFO { cbSize = System.Runtime.InteropServices.Marshal.SizeOf<Native.MONITORINFO>() };
        Native.GetMonitorInfoW(Native.MonitorFromPoint(new Native.POINT(0, 0), Native.MONITOR_DEFAULTTONEAREST), ref mi);
        return mi.rcWork;
    }

    // ---------------- 数据 ----------------

    private string StatusLine()
    {
        if (_statusOverride.Length > 0 && DateTime.UtcNow < _statusOverrideUntil) return _statusOverride;
        var snaps = ActiveDevices.Select(d => d.Snapshot).ToArray();
        if (snaps.Length == 0) return _settings.Devices.Count == 0 ? "还没配对" : "没有启用的设备";
        int online = snaps.Count(s => s.Connected);
        if (snaps.Length == 1 && online == 0) return snaps[0].Error ?? snaps[0].Status;
        return "已连接 " + online + "/" + snaps.Length + " · 总 " + snaps.Sum(s => s.Connected ? s.TotalWatts : 0).ToString("F1") + " W";
    }

    private void SetStatus(string text, double seconds = 8)
    {
        _statusOverride = text;
        _statusOverrideUntil = DateTime.UtcNow.AddSeconds(seconds);
    }

    private void UpdateTray()
    {
        var devices = ActiveDevices.Select(d => (d.Profile, Snap: d.Snapshot,
            Number: _settings.Devices.IndexOf(d.Profile) + 1)).ToArray();
        bool connected = devices.Any(d => d.Snap.Connected);
        _widget?.Apply(devices.Select(d => (d.Snap, d.Number)).ToArray());
        Color color = connected ? ColorOn : ColorOff;

        bool badge = _newVersion.Length > 0;
        string key = (connected ? "on" : "off") + (badge ? "+new" : "");
        bool iconChanged = key != _iconKey;
        if (iconChanged)
        {
            _iconKey = key;
            var next = WattIcon.Create(color, badge);
            var previous = _icon;
            _icon = next;
            // 系统需要短暂保留旧句柄，延后释放
            if (previous is not null) Task.Delay(2000).ContinueWith(_ => { try { previous.Dispose(); } catch { } });
        }

        string tip = devices.Length == 0 ? "酷态科 10 号 Ultra\n" + StatusLine()
            : string.Join("\n", devices.Select(d => d.Profile.DisplayName + " · "
                + (d.Snap.Connected ? WattStyle.Format(d.Snap.TotalWatts) + " W" : d.Snap.Error ?? d.Snap.Status)));
        if (tip.Length > 120) tip = tip[..120];

        if (iconChanged || tip != _tip)
        {
            _tip = tip;
            if (_icon is not null) _tray.Update(_icon, tip);
        }
    }

    // ---------------- 面板 ----------------

    private void TogglePanel()
    {
        var panel = PrimaryDevice?.Panel;
        if (panel is null) return;
        if (panel.Visible) { panel.HideNow("toggle"); return; }
        // 刚因为点到别处而收起（其实就是在点托盘图标）：这次点击不要再弹出来
        if ((DateTime.UtcNow - panel.LastAutoHiddenAt).TotalMilliseconds < 300) return;
        ShowPanel(true);
    }

    private void ShowPanel(bool anchorToCursor, PanelWindow.Tab? tab = null)
    {
        if (PrimaryDevice is { } device) ShowDevicePanel(device, anchorToCursor, tab);
    }

    // ---------------- 杂项 ----------------

    private static bool IsAutoStartEnabled()
    {
        try
        {
            using var key = Registry.CurrentUser.OpenSubKey(RunKeyPath);
            return key?.GetValue(RunValueName) is string s && s.Trim().Length > 0;
        }
        catch { return false; }
    }

    private void ToggleAutoStart()
    {
        try
        {
            using var key = Registry.CurrentUser.OpenSubKey(RunKeyPath, writable: true);
            if (key is null) return;
            if (IsAutoStartEnabled()) key.DeleteValue(RunValueName, throwOnMissingValue: false);
            else key.SetValue(RunValueName, "\"" + (Environment.ProcessPath ?? string.Empty) + "\" --tray-only");
            _settings.AutoStart = IsAutoStartEnabled();
            _settings.Save();
        }
        catch (Exception ex)
        {
            LogSink.Write("[autostart] " + ex.Message);
            MessageBox("写入注册表失败：" + ex.Message, Native.MB_OK | Native.MB_ICONWARNING);
        }
    }

    // 三个自绘小窗共用一把「一次只开一个」的闸：它们各自跑自己的消息循环，
    // 叠成两层嵌套循环时 Esc / 关窗的归属会变得说不清。
    private bool _modalOpen;

    private void OpenDeviceSettings(DeviceSlot device)
    {
        if (_modalOpen || !IsActive(device)) return;
        _modalOpen = true;
        try
        {
            using var w = new DeviceSettingsWindow(device.Client, device.Profile.DisplayName);
            if (w.IsValid) w.ShowModal();
        }
        finally { _modalOpen = false; }
    }

    private void OpenCapture(DeviceSlot device)
    {
        if (_modalOpen || !IsActive(device)) return;
        _modalOpen = true;
        try
        {
            using var w = new CaptureWindow(device.Client, device.Profile.DisplayName);
            if (w.IsValid) w.ShowModal();
        }
        finally { _modalOpen = false; }
    }

    private void ShowAbout()
    {
        if (_modalOpen) return;
        _modalOpen = true;
        try
        {
            using var w = new AboutWindow();
            if (w.IsValid) w.ShowModal();
        }
        finally { _modalOpen = false; }
    }

    /// <summary>
    /// 扫码配对向导：保存后只启动或重连选中的设备。
    /// </summary>
    public void ShowWizard()
    {
        if (_wizard is { IsValid: true })
        {
            _wizard.ShowWizard();
            return;
        }
        if (_wizard is not null)
        {
            var dead = _wizard;
            _wizard = null;
            dead.Dispose();
        }

        var w = new WizardWindow(_settings, _ui);
        if (!w.IsValid)
        {
            w.Dispose();
            MessageBox("向导窗口建不起来（系统资源不足或 DPI 异常），先用托盘菜单里的「打开设置文件」手工填 Mac / TokenHex。",
                Native.MB_OK | Native.MB_ICONERROR);
            return;
        }
        _wizard = w;
        w.Completed += profile =>
        {
            _wizard?.Dispose();
            _wizard = null;
            OnWizardCompleted(profile);
        };
        w.Cancelled += () =>
        {
            _wizard?.Dispose();
            _wizard = null;
        };
        w.ShowWizard();
    }

    private void OnWizardCompleted(DeviceProfile profile)
    {
        _statusOverride = string.Empty;
        _statusOverrideUntil = DateTime.MinValue;
        SetStatus("配对好了，正在连…", 20);
        var device = GetDevice(profile);
        ReconnectDevice(device);
        UpdateTray();
        _tray.ShowBalloon("配对好了", "正在连这台充电器，连上就能看功率了。");
        ShowDevicePanel(device, true);
    }

// ---------------- 安装 / 卸载 ----------------

    /// <summary>
    /// 这一版把安装做进了主程序：绿色版和安装版共用一个 exe，
    /// 「安装」= 把正在跑的这份复制到用户目录 + 开始菜单快捷方式 + HKCU 卸载入口，无需 UAC。
    /// </summary>
    private void InstallToMachine()
    {
        string dir = Installer.DefaultDir;
        if (Installer.IsInstalledHere)
        {
            MessageBox("这一份就是从安装目录跑起来的，不用再装一遍。\n\n" + Installer.SelfDir,
                Native.MB_OK | Native.MB_ICONINFORMATION);
            return;
        }

        string? existing = Installer.InstalledDir;
        string hint = existing is not null && !Installer.SamePath(existing, dir)
            ? "\n\n（这台电脑现在记的安装位置是：" + existing + "，安装会把它改到上面这个目录）"
            : string.Empty;

        int r = Native.MessageBoxW(Hwnd,
            "把「" + Installer.ShortName + "」装到这台电脑？\n\n" +
            "安装位置：" + dir + "\n" +
            "会创建开始菜单快捷方式，并在「设置 → 应用」里留下卸载入口；\n" +
            "只写当前用户（HKCU + 用户目录），不需要管理员权限。" +
            hint + "\n\n装完请从开始菜单打开装好的那一份，这份绿色版可以直接退出。",
            "安装到本机", Native.MB_YESNO | Native.MB_ICONQUESTION);
        if (r != Native.IDYES) return;

        SetStatus("正在安装…");
        _ = Task.Run(() =>
        {
            bool ok = Installer.Install(dir, IsAutoStartEnabled(), false, out var error, out var warn);
            _ui.Post(_ =>
            {
                if (ok)
                {
                    LogSink.Write("[install] 用户从托盘菜单安装成功 dir=" + dir);
                    MessageBox("已经装好了：\n" + dir +
                        "\n\n开始菜单里能找到「" + Installer.ShortName + "」，" +
                        "「设置 → 应用」里也有卸载入口。\n\n现在可以从开始菜单打开装好的那一份了。" +
                        (string.IsNullOrEmpty(warn) ? "" : "\n\n（有件事没成：" + warn + "）"),
                        Native.MB_OK | Native.MB_ICONINFORMATION);
                }
                else
                {
                    MessageBox("安装没成：" + error, Native.MB_OK | Native.MB_ICONWARNING);
                }
            }, null);
        });
    }

    private void UninstallFromMachine()
    {
        string dir = Installer.InstalledDir ?? Installer.SelfDir;
        int r = Native.MessageBoxW(Hwnd,
            "从这台电脑上卸掉「" + Installer.ShortName + "」？\n\n" +
            "会删除：" + dir + "\n" +
            "还有开始菜单快捷方式，以及「设置 → 应用」里的这条记录。\n\n" +
            "不会动 %LOCALAPPDATA%\\CuktechTray 里的设置和日志。",
            "卸载", Native.MB_YESNO | Native.MB_ICONQUESTION);
        if (r != Native.IDYES) return;

        SetStatus("正在卸载…");
        _ = Task.Run(() =>
        {
            bool ok = Installer.Uninstall(out var error);
            _ui.Post(_ =>
            {
                if (ok)
                {
                    LogSink.Write("[uninstall] 用户从托盘菜单卸载成功");
                    MessageBox("已卸载，程序就要退出了。", Native.MB_OK | Native.MB_ICONINFORMATION);
                    ExitApp();
                }
                else
                {
                    MessageBox("卸载没成：" + error, Native.MB_OK | Native.MB_ICONWARNING);
                }
            }, null);
        });
    }

    private void MessageBox(string text, uint type)
    {
        Native.MessageBoxW(Hwnd, text, "酷态科托盘", type);
    }

    private void OpenUrl(string url)
    {
        try { Native.ShellExecuteW(Hwnd, "open", url, null, null, Native.SW_SHOWNORMAL); }
        catch (Exception ex) { LogSink.Write("[update] 打开链接失败: " + ex.Message); }
    }

    private void OpenLog()
    {
        var path = Path.Combine(AppContext.BaseDirectory, "logs");
        Directory.CreateDirectory(path);
        Native.ShellExecuteW(Hwnd, "open", path, null, null, Native.SW_SHOWNORMAL);
    }

    private void OpenSettings()
    {
        if (File.Exists(Settings.FilePath))
            Native.ShellExecuteW(Hwnd, "open", Settings.FilePath, null, null, Native.SW_SHOWNORMAL);
        else
            MessageBox("配置文件不存在：\n" + Settings.FilePath + "\n\n请重新运行程序以自动导入，或手工创建。",
                Native.MB_OK | Native.MB_ICONINFORMATION);
    }

    public void ExitApp()
    {
        if (_quitting) return;
        _quitting = true;
        try { _widget?.Stop(); } catch { }
        _widget = null;
        try { _wizard?.Dispose(); } catch { }
        _wizard = null;
        try { _tray.Remove(); } catch { }
        try
        {
            if (IsValid) Native.WTSUnRegisterSessionNotification(Hwnd);
            Native.KillTimer(Hwnd, TimerId);
        }
        catch { }
        try
        {
            // 别让蓝牙断开卡住退出：最多等 1.5 秒
            foreach (var device in _devices.Values) StopDevice(device);
            Task.WhenAll(_devices.Values.Select(d => d.Stopping).Concat(_retiring.Values)).Wait(1500);
        }
        catch { }
        _icon?.Dispose();
        _icon = null;
        foreach (var device in _devices.Values) device.Panel.Dispose();
        Native.PostQuitMessage(0);
    }

    public override void Dispose()
    {
        try { Native.KillTimer(Hwnd, TimerId); } catch { }
        _icon?.Dispose();
        _icon = null;
        base.Dispose();
    }
}

/// <summary>启动时是否主动弹一次面板。</summary>
internal enum ShowOnStart
{
    None,
    Corner,
    Center,
}
