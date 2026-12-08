<a id="sym-cukcontrolapp-appdelegate-acceptprivacy-method-sig1"></a>
# `AppDelegate.acceptPrivacy(_:)`

**签名：** `private func acceptPrivacy(_ settings: inout AppSettings) -> Bool`<br>
**源码：** [CukControlApp.swift:43–65](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L43-L65)

**职责：** 首次启动要求同意隐私说明并保存选择。
**结果：** Bool 表示是否继续；存储错误显示 NSAlert 并返回 false。
**状态 / 副作用：** 仅同意后写 config.json。
**边界：** 取消/拒绝均不保存。
**并发：** 主线程同步等待用户。

```mermaid
flowchart TD
    N0["已同意则 true"]
    N1["否则显示两按钮 alert"]
    N2["拒绝 false"]
    N3["同意后改 privacyAccepted 并调用 save"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[AppDelegate.applicationDidFinishLaunching(_:)](applicationdidfinishlaunching.md#sym-cukcontrolapp-appdelegate-applicationdidfinishlaunching-method-sig1)

**需求：** [R-15](../../../../../../10-需求/产品需求索引.md)
