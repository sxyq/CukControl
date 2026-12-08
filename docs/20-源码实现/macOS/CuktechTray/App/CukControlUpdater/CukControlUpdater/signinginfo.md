<a id="sym-cukcontrolupdater-cukcontrolupdater-signinginfo-method-sig1"></a>
# `CukControlUpdater.signingInfo(_:)`

**签名：** `private static func signingInfo(_ url: URL) throws -> (identifier: String, team: String?)`<br>
**源码：** [CukControlUpdater.swift:183–196](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L183-L196)

**职责：** 读取静态代码签名标识和 team。
**结果：** 二元组；Security status 非成功、字典字段缺失均抛 NSError。
**状态 / 副作用：** 只读签名信息。
**边界：** identifier 必须存在；team 可为空。

```mermaid
flowchart TD
    N0["SecStaticCodeCreateWithPath"]
    N1["SecStaticCodeCheckValidity"]
    N2["SecCodeCopySigningInformation"]
    N3["读取 identifier/team"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[CukControlUpdater.verifyPublisher(_:)](verifypublisher.md#sym-cukcontrolupdater-cukcontrolupdater-verifypublisher-method-sig1)
- 被调者：[CukControlUpdater.failure(_:)](failure.md#sym-cukcontrolupdater-cukcontrolupdater-failure-method-sig1)

```mermaid
flowchart LR
    N0["CukControlUpdater.verifyPublisher(_:)"]
    N0 --> THIS
    N1["CukControlUpdater.failure(_:)"]
    THIS --> N1
    THIS["CukControlUpdater.signingInfo(_:)"]
```
