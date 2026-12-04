namespace CuktechTray;

internal sealed partial class TrayApp
{
    /// <summary>菜单「检查更新…」：用户主动点的，那就什么都直说。</summary>
    private void CheckUpdates() => RunUpdateCheck(true);

    /// <param name="manual">
    /// true = 用户点的菜单，有话直说（弹框、告诉他已经是最新版）；
    /// false = 启动时自动查的那一遍，安静点：只有真发现新版才点红点 + 冒个气泡，不拿弹框拦人。
    /// </param>
    private void RunUpdateCheck(bool manual)
    {
        if (_updating)
        {
            if (manual) MessageBox("正在下载新版本，等它下完再说。", Native.MB_OK | Native.MB_ICONINFORMATION);
            return;
        }

        if (_checking)
        {
            if (manual) SetStatus("正在检查更新，稍等一下…", 6);
            return;
        }

        _checking = true;
        if (manual) SetStatus("正在检查更新…", 20);
        _ = Task.Run(async () =>
        {
            var res = await UpdateCheck.RunAsync();
            _ui.Post(_ =>
            {
                _checking = false;
                AfterUpdateCheck(res, manual);
            }, null);
        });
    }

    /// <summary>
    /// 查到版本之后：能原地替换就问「下不下」，不能就老实退回打开下载页。
    /// 「不能」的三种情况都在这里提前判掉，免得下完 9 MB 才发现装不进去。
    /// </summary>
    private void AfterUpdateCheck(UpdateCheck.Result res, bool manual)
    {
        if (_quitting) return;
        var cur = UpdateCheck.Current;

        if (!res.Ok)
        {
            LogSink.Write("[update] 检查失败: " + res.Error);
            if (manual)
                MessageBox("这次没检查成：" + res.Error + "\n\n可能是没网，或者 GitHub 一时连不上。稍后再试，也可以自己去这里看：\n" +
                          UpdateCheck.RepoUrl + "/releases", Native.MB_OK | Native.MB_ICONWARNING);
            return;
        }

        if (res.Latest is null)
        {
            LogSink.Write("[update] 没读出最新版本号");
            if (manual)
                MessageBox("没读出最新版本号，自己去这里看吧：\n" + UpdateCheck.RepoUrl + "/releases",
                    Native.MB_OK | Native.MB_ICONINFORMATION);
            return;
        }

        if (res.Latest <= cur)
        {
            // 之前查到的那个版本已经不新了（或者已经装上去了）：把红点收掉
            if (_newVersion.Length > 0)
            {
                _newVersion = string.Empty;
                UpdateTray();
            }
            if (manual)
                MessageBox("已经是最新版（" + cur + "）。", Native.MB_OK | Native.MB_ICONINFORMATION);
            return;
        }

        LogSink.Write("[update] 有新版本 " + res.Latest + "（当前 " + cur + "）asset=" + res.AssetName +
                      " size=" + res.AssetSize + " sha=" + res.AssetSha256);
        SetStatus("有新版本 " + res.Latest, manual ? 30 : 120);

        string latest = res.Latest.ToString();
        bool first = _newVersion != latest;
        _newVersion = latest;
        UpdateTray();   // 托盘图标右上角点亮红点，菜单里「检查更新…」也会带上版本号

        if (!manual)
        {
            // 启动时自动查到的：不拦人，只冒一个气泡；要不要装交给用户自己点
            if (first)
                _tray.ShowBalloon("有新版本 " + res.Latest,
                    "右键点这个图标 →「检查更新…」就能自动下载替换。不想每次启动都查，可以在设置文件里把 CheckUpdatesOnStart 改成 false。",
                    Native.NIIF_INFO);
            return;
        }

        string head = "有新版了：" + res.Latest + "（你现在用的是 " + cur + "）。\n\n";

        string? blocker = null;
        if (res.AssetUrl.Length == 0) blocker = "这次发布里没找到能直接替换的 exe";
        else if (res.AssetSize <= 0) blocker = "发布里没写文件大小，没法校验";
        else if (!UpdateCheck.IsSha256(res.AssetSha256)) blocker = "发布里没写 SHA256，没法确认下到的是不是原文件";
        else if (!Updater.CanWriteDir(Installer.SelfDir)) blocker = "程序所在目录不可写（" + Installer.SelfDir + "）";

        if (blocker is not null)
        {
            LogSink.Write("[update] 不能自动更新: " + blocker);
            int openPage = Native.MessageBoxW(Hwnd,
                head + "这一份没法自动更新：" + blocker + "。\n\n现在打开下载页？",
                "检查更新", Native.MB_YESNO | Native.MB_ICONINFORMATION);
            if (openPage == Native.IDYES) OpenUrl(res.ReleaseUrl);
            return;
        }

        int go = Native.MessageBoxW(Hwnd,
            head +
            "现在下载并更新吗？\n\n" +
            "• 下载 " + Mb(res.AssetSize) + "，先校验 SHA256 再替换\n" +
            "• 装在哪就更新到哪，不需要管理员权限\n" +
            "• 换好之后程序自动重启，充电器要重新连一次（约 4 秒）\n\n" +
            "选「否」只打开下载页，不动现在的程序。",
            "检查更新", Native.MB_YESNOCANCEL | Native.MB_ICONQUESTION);

        if (go == Native.IDYES) StartUpdate(res);
        else if (go == Native.IDNO) OpenUrl(res.ReleaseUrl);
    }

    /// <summary>下载到 exe 同目录（同卷改名才是原子的），进度写进托盘悬停提示。</summary>
    private void StartUpdate(UpdateCheck.Result res)
    {
        _updating = true;
        string staged = Updater.StagedPath;
        long reported = 0;
        SetStatus("正在下载更新 0%（共 " + Mb(res.AssetSize) + "）", 600);
        LogSink.Write("[update] 开始下载 " + res.AssetUrl + " -> " + staged);

        _ = Task.Run(async () =>
        {
            void Progress(long got, long total)
            {
                if (got == reported) return;
                reported = got;
                string text = "正在下载更新 " + Percent(got, total) + "%（" + Mb(got) + "/" + Mb(total) + "）";
                _ui.Post(_ => SetStatus(text, 600), null);
            }

            var r = await Updater.DownloadAsync(res.AssetUrl, res.AssetSize, res.AssetSha256, staged, Progress, CancellationToken.None);
            _ui.Post(_ => AfterUpdateDownloaded(res, r), null);
        });
    }

    private void AfterUpdateDownloaded(UpdateCheck.Result res, Updater.DownloadResult r)
    {
        _updating = false;
        if (_quitting) return;

        if (!r.Ok)
        {
            SetStatus("更新下载失败", 30);
            int go = Native.MessageBoxW(Hwnd,
                "新版本没下载成：\n" + r.Error + "\n\n要不要打开下载页手动下载？",
                "更新没成", Native.MB_YESNO | Native.MB_ICONWARNING);
            if (go == Native.IDYES) OpenUrl(res.ReleaseUrl);
            return;
        }

        LogSink.Write("[update] 校验通过，准备替换：" + r.Path);

        // 正在跑的 exe 换不掉，只能起一份副本在自己退出后动手
        if (!Updater.LaunchApply(out var err))
        {
            LogSink.Write("[update] 起更新助手失败: " + err);
            MessageBox("新版本下载好了，但没法自动替换（" + err + "）。\n\n" +
                       "关掉本程序，再把这个文件改名成 CuktechTray.exe 覆盖原文件：\n" + r.Path,
                Native.MB_OK | Native.MB_ICONWARNING);
            return;
        }

        SetStatus("正在重启完成更新…", 600);
        MessageBox("下载好了，点确定就开始重启，几秒后自动回来。\n\n升级完充电器会重新连一次。",
            Native.MB_OK | Native.MB_ICONINFORMATION);
        ExitApp();
    }

    private static string Mb(long bytes) => bytes <= 0 ? "?" : (bytes / 1048576.0).ToString("F1") + " MB";

    private static int Percent(long got, long total) =>
        total <= 0 ? 0 : (int)Math.Clamp(got * 100L / total, 0, 100);

}
