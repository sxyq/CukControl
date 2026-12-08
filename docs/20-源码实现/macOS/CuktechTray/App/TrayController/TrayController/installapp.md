<a id="sym-traycontroller-traycontroller-installapp-method-sig1"></a>
# `TrayController.installApp()`

**签名：** `@objc private func installApp()`<br>
**源码：** [TrayController.swift:582–605](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L582-L605)

**职责：** 把当前 app 安装或替换到 /Applications/CukControl.app。
**状态 / 副作用：** 复制/替换应用 bundle；配置与采集目录在源码中保持独立路径。
**边界：** 替换前可取消。

```mermaid
flowchart TD
    N0["若已在目标则提示并返回"]
    N1["目标存在时询问替换"]
    N2["copyCurrentApp"]
    N3["成功提示、刷新登录项、terminate 当前 App"]
    N4["失败呈现错误"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 被调者：[CukControlInstaller.copyCurrentApp()](../../CukControlUpdater/CukControlInstaller/copycurrentapp.md#sym-cukcontrolupdater-cukcontrolinstaller-copycurrentapp-method-sig1)
- 被调者：[TrayController.presentAlert(title:text:)](presentalert-title-text.md#sym-traycontroller-traycontroller-presentalert-title-text-method-sig1)
- 被调者：[TrayController.refreshLoginAtStartupItem()](refreshloginatstartupitem.md#sym-traycontroller-traycontroller-refreshloginatstartupitem-method-sig1)

```mermaid
flowchart LR
    N0["CukControlInstaller.copyCurrentApp()"]
    THIS --> N0
    N1["TrayController.presentAlert(title:text:)"]
    THIS --> N1
    N2["TrayController.refreshLoginAtStartupItem()"]
    THIS --> N2
    THIS["TrayController.installApp()"]
```

**需求：** [R-12](../../../../../../10-需求/产品需求索引.md)
