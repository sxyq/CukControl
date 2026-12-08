<a id="sym-cukcontrolapp-appdelegate-applicationdidfinishlaunching-method-sig1"></a>
# `AppDelegate.applicationDidFinishLaunching(_:)`

**签名：** `func applicationDidFinishLaunching(_ notification: Notification)`<br>
**源码：** [CukControlApp.swift:15–41](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L15-L41)

**职责：** 加载本机配置并建立应用主控制器。
**状态 / 副作用：** 设置应用图标、访问 config.json、可能启动蓝牙与定时规则。
**边界：** 配置异常或隐私未接受即 NSApp.terminate。

```mermaid
flowchart TD
    N0["加载 icns、设 regular activation 并激活"]
    N1["AppSettings.load"]
    N2["acceptPrivacy"]
    N3["创建 TrayController"]
    N4["start"]
    N5["保存到 launch.controller"]
    N6["showWizardIfNeeded"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

## 相关实现
- 被调者：[AppDelegate.acceptPrivacy(_:)](acceptprivacy.md#sym-cukcontrolapp-appdelegate-acceptprivacy-method-sig1)
- 被调者：[AppSettings.load()](../../../Settings/AppSettings/AppSettings/load.md#sym-appsettings-appsettings-load-method-sig1)

```mermaid
flowchart LR
    N0["AppDelegate.acceptPrivacy(_:)"]
    THIS --> N0
    N1["AppSettings.load()"]
    THIS --> N1
    THIS["AppDelegate.applicationDidFinishLaunching(_:)"]
```

**需求：** [R-01](../../../../../../10-需求/产品需求索引.md)
