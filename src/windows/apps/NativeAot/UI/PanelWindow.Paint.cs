using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;

namespace CuktechTray;

internal sealed partial class PanelWindow
{
    // ==================== 绘制 ====================

    private Color BackdropAt(int y)
    {
        int h = Math.Max(1, Height);
        float t = Math.Clamp(y / (float)h, 0f, 1f);
        return Color.FromArgb(
            (int)Math.Round(BgTop.R + (BgBottom.R - BgTop.R) * t),
            (int)Math.Round(BgTop.G + (BgBottom.G - BgTop.G) * t),
            (int)Math.Round(BgTop.B + (BgBottom.B - BgTop.B) * t));
    }

    private void Text(Graphics g, string? text, GdiFont font, Color color, float x, float y, float w, float h,
        TextAnchor anchor = TextAnchor.Left)
    {
        if (string.IsNullOrEmpty(text)) return;
        var rect = new Rectangle((int)x, (int)y, (int)w, (int)h);
        Color c = color.A < 255 ? GdiText.Blend(color, BackdropAt(rect.Y + rect.Height / 2)) : color;
        GdiText.Draw(g, text, font, c, rect, anchor, ellipsis: true);
    }

    private int MeasureText(Graphics g, string? text, GdiFont font)
    {
        if (string.IsNullOrEmpty(text)) return 0;
        IntPtr hdc = g.GetHdc();
        try { return font.Measure(text, hdc); }
        finally { g.ReleaseHdc(hdc); }
    }

    protected override void Paint(Graphics g)
    {
        float s = Scale;
        var full = new RectangleF(0, 0, Width, Height);

        using (var path = RoundRect(full, RadiusPx))
        using (var bg = new LinearGradientBrush(new PointF(0, 0), new PointF(0, Height), BgTop, BgBottom))
            g.FillPath(bg, path);
        StrokeRound(g, new RectangleF(0, 0, Width - 1, Height - 1), RadiusPx, BorderColor, 1f);

        float pad = 16 * s;
        Text(g, _profile?.DisplayName ?? "酷态科 10 号 Ultra", _fTitle, Fg, pad, 12 * s, 150 * s, 22 * s);

        Color dotColor = _snap.Connected
            ? Ok
            : (_snap.Status.Contains('…') || _snap.Status.Contains("连接") ? Warn : Bad);
        var pinRect = PinButtonRect;
        DrawStatusLabel(g, _snap.Status, dotColor, pinRect.Left - 10 * s);

        using (var pinPath = RoundRect(pinRect, 6 * s))
        {
            // 平时不给底（0.3.3 就是这样）：常显的淡底会让顶部比旧版多一块灰斑
            Color pinBg = Pinned ? Color.FromArgb(40, Ok) : _pinHover ? Color.FromArgb(24, Fg) : Color.FromArgb(0, Fg);
            if (pinBg.A > 0)
                using (var b = new SolidBrush(pinBg)) g.FillPath(b, pinPath);
            // 不加描边：0.3.3 的图钉固定后只有一层绿底（PanelForm.cs:243-248），
            // 多描一圈边会让按钮看着比旧版亮一块
        }
        GdiText.Draw(g, Pinned ? UnpinGlyph : PinGlyph, _fIcon,
            Pinned ? Ok : (_pinHover ? Fg : Faint), pinRect, TextAnchor.Center);

        DrawTab(g, TabReadRect, "读数", _tab == Tab.Read, _hoverTab == 0);
        DrawTab(g, TabControlRect, "控制", _tab == Tab.Control, _hoverTab == 1);
        DrawTab(g, TabModeRect, "模式", _tab == Tab.Mode, _hoverTab == 2);
        DrawTab(g, TabChartRect, "曲线", _tab == Tab.Chart, _hoverTab == 3);

        if (_tab == Tab.Read) PaintReadPage(g);
        else if (_tab == Tab.Control) PaintControlPage(g);
        else if (_tab == Tab.Mode) PaintModePage(g);
        else PaintChartPage(g);

        var (footText, footColor) = FootStatus();
        Text(g, footText, _fFoot, footColor, pad, FootY * s, Width - pad * 2, 18 * s);
    }

    private void PaintReadPage(Graphics g)
    {
        float s = Scale;
        float pad = 16 * s;

        double total = _snap.TotalWatts;
        string big = _snap.Connected ? WattStyle.Format(total) : "--";
        Color bigColor = _snap.Connected ? WattStyle.Total(total) : Faint;
        var bigRect = new Rectangle((int)pad, (int)(BigY * s), (int)(220 * s), (int)(52 * s));
        GdiText.Draw(g, big, _fBig, bigColor, bigRect, TextAnchor.Left);
        int bigW = MeasureText(g, big, _fBig);
        Text(g, "W", _fUnit, Dim, pad + bigW + 4 * s, (BigY + 14) * s, 30 * s, 24 * s);
        Text(g, "总输出", _fHead, Faint, pad + bigW + 40 * s, (BigY + 16) * s, 70 * s, 20 * s);

        using (var pen = new Pen(SepColor, Math.Max(1, s)))
            g.DrawLine(pen, pad, LineY * s, Width - pad, LineY * s);

        Text(g, "接口", _fHead, Faint, pad, HeadY * s, 40 * s, 18 * s);
        Text(g, "电压", _fHead, Faint, 56 * s, HeadY * s, 76 * s, 18 * s, TextAnchor.Right);
        Text(g, "电流", _fHead, Faint, 132 * s, HeadY * s, 76 * s, 18 * s, TextAnchor.Right);
        Text(g, "功率", _fHead, Faint, 208 * s, HeadY * s, 96 * s, 18 * s, TextAnchor.Right);

        for (int i = 0; i < 4; i++)
            DrawPort(g, _snap.Ports[i], RowTop * s + i * RowStep * s, i);
    }

    private void PaintControlPage(Graphics g)
    {
        float s = Scale;
        float pad = 16 * s;

        Text(g, OpenTimer is null ? "点右边的开关，充电器立刻就断/通，不用再保存" : "右键端口可单独设定时",
            _fFoot, Dim, pad, 112 * s, 260 * s, 18 * s);
        if (OpenTimer is not null) DrawTab(g, TimerButtonRect, "本机定时…", false, false);

        Text(g, "接口", _fHead, Faint, pad, HeadY * s, 40 * s, 18 * s);
        Text(g, "实时读数", _fHead, Faint, 54 * s, HeadY * s, 120 * s, 18 * s);
        Text(g, "开关", _fHead, Faint, 256 * s, HeadY * s, 48 * s, 18 * s, TextAnchor.Right);

        for (int i = 0; i < 4; i++)
            DrawControlRow(g, _snap.Ports[i], RowTop * s + i * RowStep * s, i);
    }

    private void PaintModePage(Graphics g)
    {
        float s = Scale;
        float pad = 16 * s;
        Text(g, "点一下就切，充电器立刻换策略，不用再保存", _fFoot, Dim, pad, 100 * s, 262 * s, 18 * s);
        for (int i = 0; i < DeviceClient.SceneModes.Length; i++)
            DrawModeCard(g, ModeCardRect(i), i);
    }

    // ==================== 曲线页（0.5.4） ====================

    /// <summary>四路各自的线色：蓝 / 绿 / 橙 / 紫。挑的是深色底上能互相区分、也不跟「绿=正常、红=报错」撞的色相。</summary>
    private static readonly Color[] LineColors =
    {
        Color.FromArgb(59, 130, 246),
        Color.FromArgb(34, 197, 94),
        Color.FromArgb(245, 158, 11),
        Color.FromArgb(167, 139, 250),
    };

    /// <summary>点时长胶囊循环的四档（秒）。</summary>
    internal static readonly int[] SpanChoices = { 60, 300, 900, 1800 };

    internal int ChartSpan
    {
        get
        {
            int v = _profile?.ChartSeconds ?? _settings.ChartSeconds;
            return v >= 10 && v <= 1800 ? v : 60;
        }
    }

    internal static string SpanLabel(int sec) => sec switch
    {
        60 => "最近 1 分钟",
        300 => "最近 5 分钟",
        900 => "最近 15 分钟",
        1800 => "最近 30 分钟",
        _ => "最近 " + sec + " 秒",
    };

    /// <summary>点一下时长胶囊：在四档预设里循环；当前是自定义值（菜单里填的）就回到最小那档。</summary>
    private void CycleChartSpan()
    {
        int cur = ChartSpan;
        int next = SpanChoices[0];
        for (int i = 0; i < SpanChoices.Length; i++)
        {
            if (SpanChoices[i] == cur) { next = SpanChoices[(i + 1) % SpanChoices.Length]; break; }
        }
        SetChartSpan(next);
    }

    internal void SetChartSpan(int sec)
    {
        if (sec < 10 || sec > 1800) return;
        if (_profile is null) _settings.ChartSeconds = sec;
        else _profile.ChartSeconds = sec;
        _settings.Save();
        Invalidate();
    }

    /// <summary>纵轴顶：20W 一档向上取整，最小 20W。固定 20 的倍数，刻度写出来是整数，看着不脏。</summary>
    private static double NiceMax(double w)
        => w <= 20 ? 20 : Math.Ceiling(w / 20.0) * 20;

    private void PaintChartPage(Graphics g)
    {
        float s = Scale;
        float pad = 16 * s;
        int span = ChartSpan;

        var pts = History.Snapshot(span);
        double max = 0;
        // 每一路自己在窗口里的峰值：整条都是 0 的那一路不画线（插着但没输出，画出来就是贴在 0 轴上的一条横线，
        // 看着像坐标轴重了一条，其实一点信息都没有 —— 用户就是这么反馈的第一眼印象）
        var peakEach = new double[4];
        foreach (var p0 in pts)
        {
            for (int i = 0; i < 4; i++)
            {
                double w = p0.At(i);
                if (w > max) max = w;
                if (w > peakEach[i]) peakEach[i] = w;
            }
        }
        double top = NiceMax(max);

        // 0.5.7：副标题直接点名「现在哪几路在输出」。只有 C3 输出时，不用再去底下图例里对颜色
        Text(g, ChartSubtitle(peakEach), _fFoot, Dim, pad, 100 * s, 196 * s, 18 * s);
        var spanRect = ChartSpanRect;
        using (var path = RoundRect(spanRect, 10 * s))
        {
            using (var b = new SolidBrush(_hoverSpan ? Color.FromArgb(38, 44, 54) : Color.FromArgb(26, 30, 36)))
                g.FillPath(b, path);
            using (var pen = new Pen(BorderColor, 1f)) g.DrawPath(pen, path);
        }
        Text(g, SpanLabel(span), _fFoot, Fg, spanRect.X, spanRect.Y, spanRect.Width, spanRect.Height, TextAnchor.Center);

        int x0 = S(16 + ChartAxisW), x1 = S(DesignW - 16), y0 = S(ChartTop), y1 = S(ChartBottom);

        for (int k = 0; k <= 2; k++)
        {
            double v = top * k / 2.0;
            int y = y1 - (int)((y1 - y0) * (v / top));
            using (var pen = new Pen(k == 0 ? Color.FromArgb(52, 57, 66) : SepColor, 1f))
                g.DrawLine(pen, x0, y, x1, y);
            if (k > 0)
                Text(g, ((int)Math.Round(v)) + "W", _fFoot, Faint, pad, y - S(9), S(ChartAxisW - 4), S(16), TextAnchor.Right);
        }
        Text(g, "0W", _fFoot, Faint, pad, y1 - S(9), S(ChartAxisW - 4), S(16), TextAnchor.Right);

        // 每条线的末端位置，画完线统一在末端标口名（标在线里面会被后画的线压住）
        var endPts = new List<(PointF P, int I)>();

        if (pts.Count < 2)
        {
            Text(g, "数据还不够，等十几秒再看", _fFoot, Faint, x0, S((ChartTop + ChartBottom) / 2), x1 - x0, S(18), TextAnchor.Center);
        }
        else
        {
            double from = PowerHistory.Now - span;
            var seg = new List<PointF>();
            for (int i = 0; i < 4; i++)
            {
                if (peakEach[i] < 0.5) continue;   // 这一路整段都没输出，不画
                seg.Clear();
                using var pen = new Pen(LineColors[i], Math.Max(1f, 1.6f * s)) { LineJoin = LineJoin.Round };
                void Flush()
                {
                    if (seg.Count >= 2) g.DrawLines(pen, seg.ToArray());
                    else if (seg.Count == 1)
                        using (var b = new SolidBrush(LineColors[i]))
                            g.FillEllipse(b, seg[0].X - 1.5f * s, seg[0].Y - 1.5f * s, 3 * s, 3 * s);
                    seg.Clear();
                }
                bool hasLast = false;
                PointF last = default;
                foreach (var p0 in pts)
                {
                    double w = p0.At(i);
                    if (w < 0) { Flush(); continue; }
                    float x = x0 + (float)((p0.T - from) / span * (x1 - x0));
                    if (x < x0) x = x0;
                    if (x > x1) x = x1;
                    float y = y1 - (float)(Math.Min(w, top) / top * (y1 - y0));
                    last = new PointF(x, y);
                    hasLast = true;
                    seg.Add(last);
                }
                Flush();
                if (hasLast) endPts.Add((last, i));
            }

            // 线末端标口名：一眼看出这条线是哪一路，不用回图例对颜色。靠右了就写到线的左边，
            // 两条线末端挨太近就往下错开一行（免得叠成一坨）
            float labelW = 34 * s;
            endPts.Sort((a, b) => a.P.Y.CompareTo(b.P.Y));
            float prevY = float.MinValue;
            foreach (var (lp, li) in endPts)
            {
                float ly = lp.Y - S(18);
                if (ly < y0) ly = y0;
                if (prevY > float.MinValue && ly < prevY + S(13)) ly = prevY + S(13);
                if (ly + S(16) > y1) ly = y1 - S(16);
                prevY = ly;
                float lx = lp.X + S(5);
                if (lx + labelW > x1) lx = lp.X - S(5) - labelW;
                if (lx < x0) lx = x0;
                // 标签垫一层半透明底：线正好从字下面穿过时也读得清
                string label = NameOf(li);
                float tw = MeasureText(g, label, _fFoot);
                using (var bgPath = RoundRect(new RectangleF(lx - S(3), ly - S(1), tw + S(6), S(17)), 4 * s))
                {
                    using var bgBrush = new SolidBrush(Color.FromArgb(205, 22, 26, 32));
                    g.FillPath(bgBrush, bgPath);
                }
                Text(g, label, _fFoot, LineColors[li], lx, ly, labelW, S(16), TextAnchor.Left);
            }
        }

        // 图例：四个小方块 + 名字，一行排开
        float lx0 = pad;
        for (int i = 0; i < 4; i++)
        {
            var box = new Rectangle((int)lx0, (int)(336 * s + 3 * s), S(10), S(10));
            bool live = peakEach[i] >= 0.5;
            FillRound(g, box, 2 * s, live ? LineColors[i] : Faint);
            Text(g, NameOf(i), _fFoot, live ? Dim : Faint, lx0 + 14 * s, 334 * s, 52 * s, 16 * s);
            lx0 += 62 * s;
        }

        if (pts.Count >= 2)
        {
            double peak = 0, sum = 0;
            int n = 0;
            foreach (var p0 in pts)
            {
                double w = Math.Max(0, p0.At(0)) + Math.Max(0, p0.At(1)) + Math.Max(0, p0.At(2)) + Math.Max(0, p0.At(3));
                if (w > peak) peak = w;
                sum += w;
                n++;
            }
            Text(g, "峰值 " + WattStyle.Format(peak) + " W", _fFoot, Dim, pad, FootY * s - 18 * s, 132 * s, 16 * s);
            Text(g, "平均 " + WattStyle.Format(n > 0 ? sum / n : 0) + " W", _fFoot, Dim, 150 * s, FootY * s - 18 * s, 138 * s, 16 * s);
        }
    }

    /// <summary>图例与线末标签里的口名：C3 与 A 合并时第三路写 C3+A，分开时就是 C3。</summary>
    private string NameOf(int i) => i switch
    {
        0 => "C1",
        1 => "C2",
        2 => _snap.C3AMerged ? "C3+A" : "C3",
        _ => "A",
    };

    /// <summary>曲线页副标题：有哪几路在输出就点名，一路都没有就退回原来那句说明。</summary>
    private string ChartSubtitle(double[] peakEach)
    {
        var live = new List<string>();
        for (int i = 0; i < 4; i++)
            if (peakEach[i] >= 0.5) live.Add(NameOf(i));
        return live.Count == 0 ? "每路一条线，点右边换时长" : "在输出：" + string.Join("、", live);
    }
    private void DrawModeCard(Graphics g, Rectangle r, int index)
    {
        float s = Scale;
        var (value, name, hint) = DeviceClient.SceneModes[index];
        bool active = _snap.SceneMode == value;
        bool hover = _hoverMode == index;
        bool canWrite = CanWrite;

        int alpha = active ? 28 : hover ? 16 : 9;
        using (var path = RoundRect(r, 10 * s))
        {
            using (var b = new SolidBrush(Color.FromArgb(alpha, 255, 255, 255))) g.FillPath(b, path);
            var edge = active
                ? Color.FromArgb(canWrite ? 96 : 44, Ok)
                : Color.FromArgb(hover ? 44 : 16, 255, 255, 255);
            using (var pen = new Pen(edge, 1f)) g.DrawPath(pen, path);
        }

        if (active)
        {
            var bar = new Rectangle(r.X + S(1), r.Y + S(10), Math.Max(1, S(3)), r.Height - S(20));
            using var barPath = RoundRect(bar, 1.5f * s);
            using var barBrush = new SolidBrush(canWrite ? Ok : Color.FromArgb(110, Ok));
            g.FillPath(barBrush, barPath);
        }

        var nameColor = active ? Fg : canWrite ? Color.FromArgb(198, 205, 213) : Color.FromArgb(126, 133, 142);
        Text(g, name, _fName, nameColor, r.X + 14 * s, r.Y + 6 * s, r.Width - 84 * s, 20 * s);
        var hintColor = active ? Color.FromArgb(158, 166, 176) : Color.FromArgb(116, 124, 134);
        Text(g, hint, _fFoot, hintColor, r.X + 14 * s, r.Y + 26 * s, r.Width - 84 * s, 16 * s);

        if (active)
        {
            string tag = "当前";
            int tw = (int)(MeasureText(g, tag, _fFoot) + 16 * s);
            var tr = new Rectangle(r.Right - tw - S(12), r.Y + (r.Height - S(20)) / 2, tw, S(20));
            using (var tp = RoundRect(tr, 10 * s))
            using (var tb = new SolidBrush(Color.FromArgb(canWrite ? 60 : 34, Ok)))
                g.FillPath(tb, tp);
            Text(g, tag, _fFoot, canWrite ? Ok : Color.FromArgb(130, Ok), tr.X, tr.Y, tr.Width, tr.Height, TextAnchor.Center);
        }
    }

    private void DrawControlRow(Graphics g, PortReading p, float top, int index)
    {
        float s = Scale;
        float pad = 16 * s;
        bool on = p.Enabled;

        var barColor = !p.Enabled ? Color.FromArgb(70, 76, 86)
                     : p.Working ? WattStyle.Port(p.Watts)
                     : BarIdle;
        var bar = new Rectangle(S(4), (int)(top + 4 * s), Math.Max(1, S(3)), S(14));
        FillRound(g, bar, 1.5f * s, barColor);

        bool mergedOwner = _snap.IsMergedOwner(index);
        Text(g, mergedOwner ? Snapshot.MergedName : p.Name, _fName, on ? Fg : Color.FromArgb(80, 85, 94), pad, top, 40 * s, 22 * s);

        string vals;
        Color valColor;
        // 灰阶跟 0.3.3 完全一致：(95,100,109) 用于「已断电 / — / 空载」，别用 Dim(154,160,166)
        if (!p.Enabled) { vals = "已断电"; valColor = Color.FromArgb(95, 100, 109); }
        else if (_snap.IsMergedFollower(index)) { vals = "并入 " + Snapshot.MergedName; valColor = Color.FromArgb(95, 100, 109); }
        else if (!p.HasData) { vals = "—"; valColor = Color.FromArgb(95, 100, 109); }
        else if (p.Idle) { vals = "空载"; valColor = Color.FromArgb(95, 100, 109); }
        else
        {
            vals = p.Volts.ToString("F1") + "V · " + p.Amps.ToString("F2") + "A · " + p.Watts.ToString("F1") + "W";
            valColor = Fg;
        }
        Text(g, vals, _fVal, valColor, 54 * s, top, 196 * s, 22 * s);

        DrawSwitch(g, SwitchRect(index), p.Enabled, _hoverSwitch == index);
    }

    private void DrawSwitch(Graphics g, Rectangle r, bool on, bool hover)
    {
        float s = Scale;
        if (r.Width < 8 || r.Height < 6) return;

        bool canWrite = CanWrite;
        Color track = on
            ? (canWrite ? Ok : Color.FromArgb(56, 96, 82))
            : (canWrite ? Color.FromArgb(74, 80, 92) : Color.FromArgb(58, 63, 72));

        float radius = Math.Min(r.Width, r.Height) / 2f;
        using (var path = RoundRect(r, radius))
        {
            using (var b = new SolidBrush(track)) g.FillPath(b, path);
            using (var pen = new Pen(Color.FromArgb(hover ? 170 : 52, 255, 255, 255), 1f))
                g.DrawPath(pen, path);
        }

        int d = r.Height - S(6);
        if (d < 6) d = r.Height - 2;
        if (d < 4) return;
        int ky = r.Y + (r.Height - d) / 2;
        int kx = on ? r.Right - d - S(3) : r.X + S(3);
        using (var knob = new SolidBrush(canWrite ? Color.FromArgb(242, 246, 248) : Color.FromArgb(146, 154, 162)))
            g.FillEllipse(knob, kx, ky, d, d);

        string label = on ? "开" : "关";
        var labelColor = on ? Color.FromArgb(16, 38, 30) : Color.FromArgb(214, 221, 229);
        int lx = on ? r.X + S(7) : r.X + d + S(5);
        int lw = r.Width - d - S(9);
        if (lw > 4) Text(g, label, _fTab, labelColor, lx, r.Y, lw, r.Height);
    }

    /// <summary>
    /// 顶部状态：一个圆点 + 「已连接」几个字，**不铺任何底色、不描边**。
    /// 0.4.3 一度把底色连同文字一起去掉，用户说文字是要的，只是那块 30% 透明绿底比读数还抢眼。
    /// 文字串仍取 _snap.Status（已连接 / 连接中… / 未连接）。
    /// </summary>
    private void DrawStatusLabel(Graphics g, string text, Color dotColor, float right)
    {
        float s = Scale;
        float dot = 8 * s;
        float gap = 6 * s;
        float tw = MeasureText(g, text, _fStatus);
        float h = 22 * s;               // 跟原来胶囊同高同中线（y=11..33）
        float x = right - (dot + gap + tw);
        float y = 11 * s;
        using (var b = new SolidBrush(dotColor))
            g.FillEllipse(b, x, y + (h - dot) / 2f, dot, dot);
        Text(g, text, _fStatus, Fg, x + dot + gap, y, tw + 2 * s, h);
    }

    private void DrawTab(Graphics g, Rectangle r, string text, bool active, bool hover)
    {
        int alpha = active ? 34 : hover ? 18 : 10;
        using (var path = RoundRect(r, r.Height / 2f))
        {
            using (var b = new SolidBrush(Color.FromArgb(alpha, 255, 255, 255))) g.FillPath(b, path);
            if (active)
                using (var pen = new Pen(Color.FromArgb(70, Ok))) g.DrawPath(pen, path);
        }
        Text(g, text, _fTab, active ? Fg : Faint, r.X, r.Y, r.Width, r.Height, TextAnchor.Center);
    }

    private void DrawPort(Graphics g, PortReading p, float top, int index)
    {
        float s = Scale;
        float pad = 16 * s;
        bool on = _snap.Connected && p.Enabled;
        bool working = on && p.Working;

        var barColor = working ? WattStyle.Port(p.Watts) : BarIdle;
        var bar = new Rectangle(S(4), (int)(top + 4 * s), Math.Max(1, S(3)), S(14));
        FillRound(g, bar, 1.5f * s, barColor);

        // 合并显示（issue #1）：C3+A 共用一路功率计，正主那行写「C3+A」，另一行说明并到哪去了
        bool mergedOwner = _snap.IsMergedOwner(index);

        var nameColor = working ? Fg : p.Enabled ? Faint : Color.FromArgb(80, 85, 94);
        Text(g, mergedOwner ? Snapshot.MergedName : p.Name, _fName, nameColor, pad, top, 40 * s, 22 * s);

        if (working)
        {
            Text(g, p.Volts.ToString("F1"), _fVal, Fg, 56 * s, top, 62 * s, 22 * s, TextAnchor.Right);
            Text(g, "V", _fFoot, Faint, 56 * s + 62 * s + 1 * s, top, 12 * s, 22 * s);
            Text(g, p.Amps.ToString("F2"), _fVal, Fg, 132 * s, top, 62 * s, 22 * s, TextAnchor.Right);
            Text(g, "A", _fFoot, Faint, 132 * s + 62 * s + 1 * s, top, 12 * s, 22 * s);
            Text(g, p.Watts.ToString("F1"), _fValBold, WattStyle.Port(p.Watts), 200 * s, top, 92 * s, 22 * s, TextAnchor.Right);
            Text(g, "W", _fFoot, Faint, Width - pad - 8 * s, top, 12 * s, 22 * s);
        }
        else if (_snap.IsMergedFollower(index))
        {
            // 这一路的功率被并进了上面那行，所以不说「空闲」，直接说明它去哪了
            Text(g, "并入 " + Snapshot.MergedName, _fVal, Color.FromArgb(120, 127, 137),
                56 * s, top, Width - pad - 56 * s, 22 * s, TextAnchor.Right);
        }
        else
        {
            string hint = !p.Enabled ? "已关闭" : p.HasData ? "空闲" : "—";
            Text(g, hint, _fVal, Color.FromArgb(95, 100, 109), 56 * s, top, Width - pad - 56 * s, 22 * s, TextAnchor.Right);
        }
    }

    private (string Text, Color Color) FootStatus()
    {
        if (_footOverride.Length > 0 && DateTime.UtcNow < _footOverrideUntil)
            return (_footOverride, Fg);
        if (_status.Length > 0)
        {
            Color c = _statusKind switch
            {
                StatusKind.Ok => Ok,
                StatusKind.Bad => Bad,
                StatusKind.Busy => Dim,
                _ => Faint,
            };
            return (_status, c);
        }
        if (_snap.Error is { Length: > 0 } err) return (err, Bad);
        if (_snap.At == DateTime.MinValue) return ("等待数据…", Faint);
        return ("固件 " + (_snap.Firmware.Length > 0 ? _snap.Firmware : "?") + " · 更新 " + _snap.At.ToString("HH:mm:ss"), Faint);
    }

    // ==================== 命中区域 ====================

    private Rectangle TabReadRect => new(S(16), S(TabY), S(TabW), S(TabH));

    private Rectangle TabControlRect
    {
        get
        {
            var r = TabReadRect;
            return new Rectangle(r.Right + S(TabGap), r.Y, r.Width, r.Height);
        }
    }

    private Rectangle TabModeRect
    {
        get
        {
            var r = TabControlRect;
            return new Rectangle(r.Right + S(TabGap), r.Y, r.Width, r.Height);
        }
    }

    private Rectangle TabChartRect
    {
        get
        {
            var r = TabModeRect;
            return new Rectangle(r.Right + S(TabGap), r.Y, r.Width, r.Height);
        }
    }

    /// <summary>曲线页右上角那枚「最近 N 分钟」胶囊，点一下换一档。</summary>
    private Rectangle ChartSpanRect => new(Width - S(16) - S(92), S(94), S(92), S(20));
    private Rectangle TimerButtonRect => new(Width - S(108), S(107), S(92), S(24));

}
