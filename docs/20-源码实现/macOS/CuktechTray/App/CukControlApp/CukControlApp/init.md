<a id="sym-cukcontrolapp-cukcontrolapp-init-initializer-sig1"></a>
# `CukControlApp.init()`

**签名：** `init()`<br>
**源码：** [CukControlApp.swift:83–109](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L83-L109)

**职责：** 处理更新 helper、版本与 bundle 自测命令行模式。
**结果：** 无返回；helper 错误弹 alert 后 exit(1)。
**状态 / 副作用：** CLI 模式可退出进程；selftest 只读取 bundle 资源。
**边界：** apply-update 参数数不符时不进入该分支。

```mermaid
flowchart TD
    N0["仅 7 个参数且第 1 个是 --apply-update 时调用 applyStagedUpdate，显示可选提示后 exit(0)"]
    N1["含 --version 时打印 BuildInfo.version 后退出"]
    N2["含 --selftest 时核对 bundle id/version/icon/设备 PNG 后按结果退出"]
    N3["否则进入普通 SwiftUI 生命周期"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 被调者：[CukControlUpdater.applyStagedUpdate(_:)](../../CukControlUpdater/CukControlUpdater/applystagedupdate.md#sym-cukcontrolupdater-cukcontrolupdater-applystagedupdate-method-sig1)
