# `AppDelegate`

源码：[CukControlApp.swift:12–78](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L12-L78)

## 属性
- `launch`
- `dashboardWindow`

## 实现入口
- [applicationDidFinishLaunching(_:)](applicationdidfinishlaunching.md#sym-cukcontrolapp-appdelegate-applicationdidfinishlaunching-method-sig1)
- `showDashboardWindow()`：按需创建或显示 AppKit 监测窗口，并刷新设备快照。
- `windowWillClose(_:)`：结束该窗口的 Metal 视图，解除窗口引用并延后释放内容控制器。
- [acceptPrivacy(_:)](acceptprivacy.md#sym-cukcontrolapp-appdelegate-acceptprivacy-method-sig1)
- [applicationShouldTerminate(_:)](applicationshouldterminate.md#sym-cukcontrolapp-appdelegate-applicationshouldterminate-method-sig1)
- [applicationShouldHandleReopen(_:hasVisibleWindows:)](applicationshouldhandlereopen-hasvisiblewindows.md#sym-cukcontrolapp-appdelegate-applicationshouldhandlereopen-hasvisiblewindows-method-sig1)
