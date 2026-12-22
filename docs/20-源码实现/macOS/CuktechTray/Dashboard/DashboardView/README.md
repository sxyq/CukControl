# `DashboardView.swift`

源码：`src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift`

`NavigationSplitView` 左侧侧栏与右侧详情区域分别用 `WindowBackdrop` 系统材质延伸到标题栏上方；仅背景层忽略顶部安全区域，列表与业务视图保留原布局及系统窗口按钮区域。

主窗口关闭时清除当前报告样本、选区统计与曲线投影；重新打开时从当前设备快照同步。历史列表首次出现时读取归档摘要，选中报告后载入对应完整样本。

## 类型
- [CaptureArchiveMenu](CaptureArchiveMenu/README.md)
- [DashboardToolbar](DashboardToolbar/README.md)
- [DashboardSidebarStatus](DashboardSidebarStatus/README.md)
- [DashboardView](DashboardView/README.md)
