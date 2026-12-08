<a id="sym-cukcontrolupdater-cukcontrolinstaller-copycurrentapp-method-sig1"></a>
# `CukControlInstaller.copyCurrentApp()`

**签名：** `static func copyCurrentApp() throws`<br>
**源码：** [CukControlUpdater.swift:24–37](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L24-L37)

**职责：** 把当前 app 安装到 /Applications/CukControl.app。
**状态 / 副作用：** 替换或新建 /Applications/CukControl.app；不触碰 AppSettings.directory。
**边界：** 目标路径已是当前 bundle 时不复制。

```mermaid
flowchart TD
    N0["标准化当前 bundle 路径"]
    N1["若已是目标则结束"]
    N2["创建同父目录随机临时 app"]
    N3["复制"]
    N4["目标存在则 replaceItemAt，否则 move"]
    N5["defer 清临时路径"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 调用者：[TrayController.installApp()](../../TrayController/TrayController/installapp.md#sym-traycontroller-traycontroller-installapp-method-sig1)
