<a id="sym-cukcontrolapp-cukcontrolapp-body-getter-sig1"></a>
# `CukControlApp.body`

**签名：** `var body: some Scene { get }`<br>
**源码：** [CukControlApp.swift:110–137](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L110-L137)

**职责：** 声明 monitor window、大小与应用菜单命令。
**结果：** SwiftUI Scene；无错误。
**状态 / 副作用：** 按钮点击才触发相应窗口动作。
**边界：** controller 未建立时可选回调不执行。

```mermaid
flowchart TD
    N0["建 monitor Window 与 LaunchDashboard"]
    N1["设最小/默认尺寸、启动展示与 resizability"]
    N2["替换关于、显示监测窗口、设备设置命令"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [window-buildinfo-appname-id-monitor](body/closures/window-buildinfo-appname-id-monitor.md#sym-cukcontrolapp-cukcontrolapp-body-closure-window-buildinfo-appname-id-monitor-closure-sig1)
- [commands](body/closures/commands.md#sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-sig1)

## 相关实现
- 被调者：[CukControlApp.body.closure@commands](body/closures/commands.md#sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-sig1)
- 被调者：[CukControlApp.body.closure@window-buildinfo-appname-id-monitor](body/closures/window-buildinfo-appname-id-monitor.md#sym-cukcontrolapp-cukcontrolapp-body-closure-window-buildinfo-appname-id-monitor-closure-sig1)
