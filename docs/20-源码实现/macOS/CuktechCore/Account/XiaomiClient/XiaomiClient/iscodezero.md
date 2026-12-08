<a id="sym-xiaomiclient-xiaomiclient-iscodezero-method-sig1"></a>
# `XiaomiClient.isCodeZero(_:)`

**签名：** `static func isCodeZero(_ value: JSONValue) -> Bool`<br>
**源码：** [XiaomiClient.swift:660–666](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L660-L666)

**职责：** 判定 JSON code 是否为整数零。
**结果：** 仅 number/string 调 intValue 并比较 0。
**边界：** 缺失或类型不符 false。

## 相关实现
- 调用者：[XiaomiClient.collectDevices(region:homes:)](collectdevices-region-homes.md#sym-xiaomiclient-xiaomiclient-collectdevices-region-homes-method-sig1)
- 调用者：[XiaomiClient.fetchBeaconKeyToken(region:did:)](fetchbeaconkeytoken-region-did.md#sym-xiaomiclient-xiaomiclient-fetchbeaconkeytoken-region-did-method-sig1)
- 调用者：[XiaomiClient.pickRegion()](pickregion.md#sym-xiaomiclient-xiaomiclient-pickregion-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.collectDevices(region:homes:)"]
    N0 --> THIS
    N1["XiaomiClient.fetchBeaconKeyToken(region:did:)"]
    N1 --> THIS
    N2["XiaomiClient.pickRegion()"]
    N2 --> THIS
    THIS["XiaomiClient.isCodeZero(_:)"]
```

**测试：** [testHasValueAndIsCodeZero · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
