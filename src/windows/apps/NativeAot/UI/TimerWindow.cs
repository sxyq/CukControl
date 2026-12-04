using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;

namespace CuktechTray;

internal sealed class TimerWindow : WinBase
{
    private const int DesignW = 460, DesignH = 376, Pad = 24;
    private const int Clock = 20, Repeat = 21, Manage = 22, Add = 23, Close = 24;
    private static readonly Color BgTop = Color.FromArgb(34, 38, 45), BgBottom = Color.FromArgb(20, 23, 28);
    private static readonly Color Edge = Color.FromArgb(58, 64, 74), Fg = Color.FromArgb(232, 234, 237);
    private static readonly Color Dim = Color.FromArgb(178, 186, 196);
    private static readonly string[] Ports = { "全部口", "C1", "C2", "C3", "A" };
    private static readonly string[] Times = { "30 分钟", "1 小时", "2 小时", "自定义", "指定钟点" };
    private static readonly int[] Minutes = { 30, 60, 120 };

    private readonly DeviceProfile _device;
    private readonly Func<TimerRule, bool> _add;
    private readonly Action<TimerRule> _cancel;
    private int _port, _when, _hover = -1, _pressed = -1;
    private int _clock = 2200, _customMinutes = 15;
    private bool _daily;
    private GdiFont? _title, _body;

    public TimerWindow(DeviceProfile device, int port, Func<TimerRule, bool> add, Action<TimerRule> cancel)
    {
        _device = device;
        _port = port + 1;
        _add = add;
        _cancel = cancel;
        CreateWin(DesignW, DesignH, Native.WS_EX_TOOLWINDOW, Native.WS_POPUP, IntPtr.Zero, "timer");
        if (IsValid) ApplyScale();
    }

    private bool IsClock => _when == 4;
    private TimeOnly ClockTime => new(_clock / 100, _clock % 100);
    private string ClockText => ClockTime.ToString("HH:mm", System.Globalization.CultureInfo.InvariantCulture);
    private int DelayMinutes => _when == 3 ? _customMinutes : Minutes[_when];
    private int S(int value) => (int)(value * Scale);
    private Rectangle R(int x, int y, int w, int h) => new(S(x), S(y), S(w), S(h));

    public void ShowModal()
    {
        if (!IsValid) return;
        Native.GetCursorPos(out var cursor);
        var mi = new Native.MONITORINFO { cbSize = Marshal.SizeOf<Native.MONITORINFO>() };
        Native.GetMonitorInfoW(Native.MonitorFromPoint(cursor, Native.MONITOR_DEFAULTTONEAREST), ref mi);
        var area = mi.rcWork;
        int w = S(DesignW), h = S(DesignH);
        Native.SetWindowPos(Hwnd, (IntPtr)Native.HWND_TOPMOST, area.Left + Math.Max(0, (area.Width - w) / 2),
            area.Top + Math.Max(0, (area.Height - h) / 2), w, h, Native.SWP_SHOWWINDOW);
        Native.SetForegroundWindow(Hwnd);
        Native.SetFocus(Hwnd);
        Native.SetTimer(Hwnd, (UIntPtr)1, 1000, IntPtr.Zero);
        while (IsValid)
        {
            int r = Native.GetMessageW(out var msg, IntPtr.Zero, 0, 0);
            if (r == 0) Native.PostQuitMessage((int)msg.wParam);
            if (r <= 0) break;
            Native.TranslateMessage(ref msg);
            Native.DispatchMessageW(ref msg);
        }
    }

    private void ApplyScale()
    {
        _title?.Dispose();
        _body?.Dispose();
        _title = GdiFont.Create("Microsoft YaHei UI", 14, Scale, bold: true);
        _body = GdiFont.Create("Microsoft YaHei UI", 10, Scale);
        Native.SetWindowPos(Hwnd, IntPtr.Zero, 0, 0, S(DesignW), S(DesignH),
            Native.SWP_NOMOVE | Native.SWP_NOZORDER | Native.SWP_NOACTIVATE);
        SetRoundedRegion(S(14));
        Invalidate();
    }

    private Rectangle ButtonRect(int id) => id switch
    {
        >= 0 and < 5 => R(Pad + id * 84, 104, 76, 30),
        >= 10 and < 15 => R(Pad + (id - 10) * 84, 166, 76, 30),
        Clock => R(Pad, 208, 100, 32),
        Repeat => R(132, 208, 108, 32),
        Manage => R(Pad, 316, 148, 36),
        Add => R(220, 316, 124, 36),
        Close => R(352, 316, 84, 36),
        _ => Rectangle.Empty,
    };

    private int Hit(int x, int y)
    {
        for (int i = 0; i < 5; i++) if (ButtonRect(i).Contains(x, y)) return i;
        for (int i = 10; i < 15; i++) if (ButtonRect(i).Contains(x, y)) return i;
        for (int i = IsClock ? Clock : Manage; i <= Close; i++)
            if (ButtonRect(i).Contains(x, y) && (i != Add || _device.Enabled)
                && (i != Manage || _device.Timers.Count > 0)) return i;
        return -1;
    }

    protected override void OnDpiChanged(float scale, Native.RECT suggested) => ApplyScale();
    protected override void OnTimer(int id) => Invalidate();
    protected override bool WantsHandCursor(int x, int y) => Hit(x, y) >= 0;
    protected override void OnMouseMove(int x, int y, bool entering)
    {
        int hit = Hit(x, y);
        if (_hover != hit) { _hover = hit; Invalidate(); }
    }
    protected override void OnMouseLeave() { _hover = -1; Invalidate(); }
    protected override void OnLeftDown(int x, int y) => _pressed = Hit(x, y);
    protected override void OnLeftUp(int x, int y)
    {
        int id = Hit(x, y);
        if (id != _pressed) return;
        _pressed = -1;
        switch (id)
        {
            case >= 0 and < 5: _port = id; break;
            case 13:
                if (NumberWindow.Ask("自定义延时", _device.DisplayName, "分钟", 1, 1440, _customMinutes,
                        "可以填 1 到 1440 分钟") is int minutes)
                {
                    _customMinutes = minutes;
                    _when = 3;
                }
                break;
            case >= 10 and < 15: _when = id - 10; break;
            case Clock:
                if (NumberWindow.Ask("指定钟点", _device.DisplayName, "HHMM", 0, 2359, _clock,
                        "输入 24 小时制钟点，例如 2230", clock: true) is int time) _clock = time;
                break;
            case Repeat: _daily = !_daily; break;
            case Manage: ShowPlans(); break;
            case Add: AddPlan(); return;
            case Close: Native.DestroyWindow(Hwnd); return;
        }
        Invalidate();
    }

    protected override void OnKeyDown(int vk)
    {
        if (vk == 27) Native.DestroyWindow(Hwnd);
        else if (vk == 13) AddPlan();
    }

    private void AddPlan()
    {
        if (!_device.Enabled) return;
        var now = DateTimeOffset.Now;
        var rule = new TimerRule
        {
            Port = _port - 1,
            Kind = IsClock ? "clock" : "after",
            Minutes = IsClock ? 0 : DelayMinutes,
            AtLocal = IsClock ? ClockText : "",
            Daily = IsClock && _daily,
            CreatedUnix = now.ToUnixTimeSeconds(),
            DueUnix = IsClock && _daily ? 0 :
                (IsClock ? TimerRule.NextClock(now, ClockTime) : now.AddMinutes(DelayMinutes)).ToUnixTimeSeconds(),
        };
        if (_add(rule)) Native.DestroyWindow(Hwnd);
    }

    private void ShowPlans()
    {
        if (!Native.GetCursorPos(out var pt)) return;
        var items = _device.Timers.Select(rule =>
            MenuEntry.Item("取消 · " + rule.WhenLabel + " · " + rule.WhatLabel, () => _cancel(rule))).ToArray();
        if (items.Length > 0) NativeMenu.Show(Hwnd, items, pt.X, pt.Y);
    }

    protected override void Paint(Graphics g)
    {
        if (_title is null || _body is null) return;
        g.SmoothingMode = SmoothingMode.AntiAlias;
        var rect = new RectangleF(0, 0, Width, Height);
        using (var path = RoundRect(rect, S(14)))
        using (var bg = new LinearGradientBrush(rect, BgTop, BgBottom, 90f))
            g.FillPath(bg, path);
        StrokeRound(g, new RectangleF(0, 0, Width - 1, Height - 1), S(14), Edge, 1f);

        void Text(string text, int y, Color color) =>
            GdiText.Draw(g, text, _body, color, R(Pad, y, DesignW - Pad * 2, 21), TextAnchor.Left, ellipsis: true);
        GdiText.Draw(g, "本机定时关闭 · " + _device.DisplayName, _title, Fg,
            R(Pad, 16, DesignW - Pad * 2, 26), TextAnchor.Left, ellipsis: true);
        Text("电脑与程序需运行；到期两小时内恢复会补执行。", 48, Dim);
        Text("关闭范围", 80, Dim);
        for (int i = 0; i < Ports.Length; i++) Chip(g, i, Ports[i], i == _port);
        Text("执行时间", 142, Dim);
        for (int i = 0; i < Times.Length; i++) Chip(g, i + 10, Times[i], i == _when);
        if (IsClock)
        {
            Chip(g, Clock, ClockText + "…", true);
            Chip(g, Repeat, _daily ? "每天" : "只这一次", _daily);
            Text(_daily ? "每天 " + ClockText : "下次 " + TimerRule.NextClock(DateTimeOffset.Now, ClockTime).ToString("MM-dd HH:mm"),
                246, Dim);
        }
        else Text(DelayMinutes + " 分钟后关闭（仅一次）", 246, Dim);
        Text(_device.Enabled ? "断连最多等五分钟；充电器倒计时在设备设置。" : "设备已停用，到期计划会跳过。", 278, Dim);
        Chip(g, Manage, "查看／取消（" + _device.Timers.Count + "）", false, _device.Timers.Count > 0);
        Chip(g, Add, "添加定时", true, _device.Enabled, primary: true);
        Chip(g, Close, "关闭", false);
    }

    private void Chip(Graphics g, int id, string text, bool selected, bool enabled = true, bool primary = false)
    {
        var r = ButtonRect(id);
        Color fill = primary && enabled ? WattStyle.Ok : selected && enabled ? Color.FromArgb(38, 62, 54)
            : _hover == id ? Color.FromArgb(46, 52, 62) : Color.FromArgb(38, 43, 51);
        FillRound(g, r, S(7), fill);
        StrokeRound(g, r, S(7), selected && enabled ? WattStyle.Ok : Edge, 1f);
        var fg = !enabled ? WattStyle.Dim : primary ? BgBottom : selected ? WattStyle.Ok : Fg;
        GdiText.Draw(g, text, _body!, fg, r, TextAnchor.Center, ellipsis: true);
    }

    public override void Dispose()
    {
        _title?.Dispose();
        _body?.Dispose();
        base.Dispose();
    }
}
