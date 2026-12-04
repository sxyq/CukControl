namespace CuktechTray;

internal sealed partial class TrayApp
{
    // ---------------- 菜单 ----------------

    /// <summary>--menu-demo：启动后把右键菜单摊在固定位置，方便截图比对（给文档/视频用）。</summary>
    public void DemoMenu()
    {
        _ = Task.Run(async () =>
        {
            await Task.Delay(1200);
            _ui.Post(_ =>
            {
                // 截图/视频要的是「已连接 · 总 6.0 W」那一行，跟面板渲染图同一组数；
                // 演示模式没有真设备，所以直接借 SetStatus 的临时状态行（10 分钟足够截图）。
                SetStatus("已连接 · 总 6.0 W", 600);
                NativeMenu.Show(Hwnd, BuildMenu(), 200, 200);
                LogSink.Write("[menu] demo shown");
            }, null);
        });
    }

    /// <summary>--menu-demo-taskbar：只摊出「任务栏数字」这一层子菜单，给截图与人工核对用。</summary>
    public void DemoMenuTaskbar()
    {
        _ = Task.Run(async () =>
        {
            await Task.Delay(1200);
            _ui.Post(_ =>
            {
                SetStatus("已连接 · 总 6.0 W", 600);
                NativeMenu.Show(Hwnd, TaskbarItems(), 200, 140);
                LogSink.Write("[menu] taskbar demo shown");
            }, null);
        });
    }

    private void ShowTrayMenu()
    {
        if (!Native.GetCursorPos(out var pt)) return;
        NativeMenu.Show(Hwnd, BuildMenu(), pt.X, pt.Y);
    }

    private MenuEntry[] BuildMenu()
    {
        var items = new List<MenuEntry>();
        if (PrimaryDevice is { } primary)
        {
            if (_settings.Devices.Count == 1) items.AddRange(DeviceItems(primary.Profile));
            else items.Add(MenuEntry.BoldItem("显示功率面板", () => ShowDevicePanel(primary, true)));
        }
        if (_settings.Devices.Count > 1 || PrimaryDevice is null)
            for (int i = 0; i < _settings.Devices.Count; i++)
            {
                var profile = _settings.Devices[i];
                items.Add(MenuEntry.WithSub((i + 1) + ". " + profile.DisplayName
                    + (profile.Enabled ? "" : "（已停用）"), DeviceItems(profile)));
            }
        items.AddRange(new[]
        {
            MenuEntry.Item("添加或重新配对设备…", ShowWizard),
            MenuEntry.WithSub("任务栏数字", TaskbarItems()),
            MenuEntry.Dim(StatusLine()),
            MenuEntry.Sep(),
            MenuEntry.CheckItem("随 Windows 启动", IsAutoStartEnabled(), ToggleAutoStart),
            Installer.IsInstalledHere
                ? MenuEntry.Item("从这台电脑卸载…", UninstallFromMachine)
                : MenuEntry.Item("安装到本机…", InstallToMachine),
            _newVersion.Length > 0
                ? MenuEntry.DotItem("检查更新…（有 " + _newVersion + "）", CheckUpdates)
                : MenuEntry.Item("检查更新…", CheckUpdates),
            MenuEntry.Item("关于…", ShowAbout),
            MenuEntry.Item("打开日志", OpenLog),
            MenuEntry.Item("设置文件", OpenSettings),
            MenuEntry.Sep(),
            MenuEntry.Item("退出", ExitApp),
        });
        return items.ToArray();
    }

    private MenuEntry[] DeviceItems(DeviceProfile profile)
    {
        var items = new List<MenuEntry>();
        if (_devices.TryGetValue(profile, out var device) && IsActive(device))
        {
            var panel = device.Panel;
            items.AddRange(new[]
            {
                MenuEntry.Item("显示功率面板", () => ShowDevicePanel(device, true)),
                MenuEntry.Item("显示控制页（四路开关）", () => ShowDevicePanel(device, true, PanelWindow.Tab.Control)),
                MenuEntry.Item("设备设置（含设备倒计时）…", () => OpenDeviceSettings(device)),
                MenuEntry.Item("单口采集（按秒算电量）…", () => OpenCapture(device)),
                MenuEntry.WithSub("充电模式", DeviceClient.SceneModes.Select(m => new MenuEntry
                {
                    Text = m.Name,
                    Checked = device.Client.SceneMode == m.Value,
                    Enabled = device.Client.IsReady,
                    Click = () => SetSceneModeFromMenu(device, m.Value, m.Name),
                }).ToArray()),
                MenuEntry.CheckItem("固定面板到桌面", panel.Pinned, () =>
                {
                    if (!panel.Visible) ShowDevicePanel(device, true);
                    panel.TogglePin();
                }),
                MenuEntry.CheckItem("面板始终在最前", panel.AlwaysOnTop, () =>
                {
                    panel.ToggleAlwaysOnTop();
                    profile.PanelAlwaysOnTop = panel.AlwaysOnTop;
                    _settings.Save();
                }),
                MenuEntry.WithSub("功率曲线时长", ChartItems(panel)),
                MenuEntry.Item("重置面板位置", () => ResetPanelPosition(device)),
                MenuEntry.Item("重新连接", () => ReconnectDevice(device)),
            });
        }
        if (profile.IsComplete)
        {
            items.Add(MenuEntry.Item("本机定时关闭…", () => OpenTimer(profile)));
            items.Add(MenuEntry.Item(profile.Enabled ? "停用设备" : "启用设备", () => ToggleDevice(profile)));
        }
        items.Add(MenuEntry.Item("重命名…", () => RenameDevice(profile)));
        items.Add(MenuEntry.Item("忘记设备…", () => ForgetDevice(profile)));
        return items.ToArray();
    }

    private async void SetSceneModeFromMenu(DeviceSlot device, int mode, string name)
    {
        if (!IsActive(device)) return;
        var res = await device.Client.SetSceneModeAsync(mode);
        _ui.Post(_ =>
        {
            if (!IsActive(device)) return;
            string label = device.Profile.DisplayName + " · ";
            if (res.Ok) SetStatus(label + "充电模式已切到「" + name + "」");
            else _tray.ShowBalloon(label + "充电模式没切成", res.Error, Native.NIIF_WARNING);
        }, null);
    }

    private void ToggleTaskbarWidget()
    {
        if (_widget is null)
        {
            _widget = new TaskbarWindow(_settings, () => ShowPanel(true));
            UpdateTray();
        }
        else
        {
            _widget.Stop();
            _widget = null;
        }

        _settings.TaskbarWidget = _widget is not null;
        _settings.Save();
        LogSink.Write("[taskbar] enabled=" + (_widget is not null));
    }

    /// <summary>
    /// 任务栏数字那一摊的菜单（0.5.4，issue #7）：开关、四档位置、四档大小、两处自定义、状态行、重置。
    /// 系统菜单也只支持一层子菜单，所以这里全部压平成一行一行的单选。
    /// </summary>
    private MenuEntry[] TaskbarItems()
    {
        bool on = _widget is not null;
        var place = _widget?.Place ?? TaskbarWindow.ParsePlace(_settings.TaskbarPlace);
        int wdip = TaskbarWindow.ClampWidth(_settings.TaskbarWidthDip);

        string now = _widget is not null ? _widget.Describe() : "现在：任务栏数字没开";

        return new[]
        {
            MenuEntry.CheckItem("显示在任务栏（序号对应设备菜单）", on, ToggleTaskbarWidget),
            MenuEntry.Sep(),
            MenuEntry.RadioItem("贴在开始菜单左边（自动）", place == TaskbarPlace.Auto, () => SetTaskbarPlace(TaskbarPlace.Auto)),
            MenuEntry.RadioItem("屏幕正中", place == TaskbarPlace.Center, () => SetTaskbarPlace(TaskbarPlace.Center)),
            MenuEntry.RadioItem("靠托盘左边", place == TaskbarPlace.Right, () => SetTaskbarPlace(TaskbarPlace.Right)),
            MenuEntry.RadioItem(place == TaskbarPlace.Custom
                    ? "自定义左边距…（现在是 " + (int)Math.Round(_settings.TaskbarLeftDip) + "）"
                    : "自定义左边距…",
                place == TaskbarPlace.Custom, AskTaskbarLeft),
            MenuEntry.Sep(),
            MenuEntry.RadioItem("小（9.5 号 · 宽 72）", wdip == 72, () => SetTaskbarWidth(72)),
            MenuEntry.RadioItem("中（11 号 · 宽 84）", wdip == 84, () => SetTaskbarWidth(84)),
            MenuEntry.RadioItem("大（13 号 · 宽 104）", wdip == 104, () => SetTaskbarWidth(104)),
            MenuEntry.RadioItem(wdip != 72 && wdip != 84 && wdip != 104
                    ? "自定义宽度…（现在是 " + wdip + "）"
                    : "自定义宽度…",
                wdip != 72 && wdip != 84 && wdip != 104, AskTaskbarWidth),
            MenuEntry.Sep(),
            MenuEntry.Dim(now),
            MenuEntry.Item("重置位置与大小（回自动 + 宽 84）", ResetTaskbarPosition),
        };
    }

    /// <summary>
    /// 曲线页「最近多久」的档位。面板上点那颗胶囊也能换，两边读写的是同一个 settings.ChartSeconds，
    /// 所以菜单里选了之后回到面板就是新时长。
    /// </summary>
    private static MenuEntry[] ChartItems(PanelWindow panel)
    {
        return PanelWindow.SpanChoices.Select(sec =>
            MenuEntry.RadioItem(PanelWindow.SpanLabel(sec), panel.ChartSpan == sec, () => panel.SetChartSpan(sec))).ToArray();
    }

    private void SetTaskbarPlace(TaskbarPlace place)
    {
        if (_widget is not null) _widget.SetPlace(place);
        else
        {
            _settings.TaskbarPlace = TaskbarWindow.PlaceKey(place);
            _settings.Save();
        }
        SetStatus("任务栏数字位置：" + TaskbarPlaceName(place));
    }

    private void SetTaskbarWidth(int dip)
    {
        if (_widget is not null) _widget.SetWidthDip(dip);
        else
        {
            _settings.TaskbarWidthDip = TaskbarWindow.ClampWidth(dip);
            _settings.Save();
        }
        SetStatus("任务栏数字宽度：" + dip + "（字号约 " + (11.0 * dip / 84).ToString("F1") + " 号）");
    }

    private static string TaskbarPlaceName(TaskbarPlace place) => place switch
    {
        TaskbarPlace.Center => "屏幕正中",
        TaskbarPlace.Right => "靠托盘左边",
        TaskbarPlace.Custom => "自定义左边距",
        _ => "贴开始菜单左边（自动）",
    };

    /// <summary>「自定义左边距」：弹一个输入窗，填 dip。</summary>
    private void AskTaskbarLeft()
    {
        int min = 0, max = 1200, cur = 0;
        if (_widget is not null)
        {
            var lim = _widget.PlaceLimits();
            min = lim.Min;
            max = lim.Max;
            cur = (int)Math.Round(_settings.TaskbarLeftDip >= 0 ? _settings.TaskbarLeftDip : 0);
        }

        var v = NumberWindow.Ask(
            "自定义左边距",
            "从任务栏最左边算起（拖过就记成这个值）",
            "dip",
            min,
            max,
            Math.Clamp(cur, min, max),
            "可以填 " + min + " 到 " + max);

        if (v is null)
        {
            SetStatus("没改任务栏数字位置");
            return;
        }

        if (_widget is not null) _widget.SetCustomLeft(v.Value);
        else
        {
            _settings.TaskbarLeftDip = v.Value;
            _settings.TaskbarPlace = TaskbarWindow.PlaceKey(TaskbarPlace.Custom);
            _settings.Save();
        }
        SetStatus("任务栏数字左边距：" + v.Value + " dip");
    }

    /// <summary>「自定义宽度」：宽度 56..160 dip，字号跟着变。</summary>
    private void AskTaskbarWidth()
    {
        int cur = TaskbarWindow.ClampWidth(_settings.TaskbarWidthDip);
        var v = NumberWindow.Ask(
            "自定义宽度",
            "字号跟着宽度等比变，84 就是 11 号字",
            "dip",
            TaskbarWindow.MinWidthDip,
            TaskbarWindow.MaxWidthDip,
            cur,
            "可以填 " + TaskbarWindow.MinWidthDip + " 到 " + TaskbarWindow.MaxWidthDip);

        if (v is null)
        {
            SetStatus("没改任务栏数字宽度");
            return;
        }

        SetTaskbarWidth(v.Value);
    }

    private void ResetTaskbarPosition()
    {
        if (_widget is null)
        {
            _settings.TaskbarLeftDip = -1;
            _settings.TaskbarPlace = TaskbarWindow.PlaceKey(TaskbarPlace.Auto);
            _settings.TaskbarWidthDip = TaskbarWindow.BaseWidthDip;
            _settings.Save();
            SetStatus("任务栏功率没开，位置与大小已重置");
            return;
        }

        _widget.ResetPosition();
        SetStatus("任务栏数字已回到开始按钮左边（宽 84）");
    }

}
