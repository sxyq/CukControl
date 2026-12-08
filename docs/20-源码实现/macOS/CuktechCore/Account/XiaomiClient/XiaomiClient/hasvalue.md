<a id="sym-xiaomiclient-xiaomiclient-hasvalue-method-sig1"></a>
# `XiaomiClient.hasValue(_:)`

**签名：** `static func hasValue(_ value: String?) -> Bool`<br>
**源码：** [XiaomiClient.swift:655–658](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L655-L658)

**职责：** 按协议判断值是否有效。
**结果：** nil/空/精确 0/false 为 false。
**边界：** 大小写敏感；O(n)。

## 相关实现
- 调用者：[XiaomiClient.collectDevices(region:homes:)](collectdevices-region-homes.md#sym-xiaomiclient-xiaomiclient-collectdevices-region-homes-method-sig1)
- 调用者：[XiaomiClient.devices()](devices.md#sym-xiaomiclient-xiaomiclient-devices-method-sig1)
- 调用者：[XiaomiClient.isLoggedIn](isloggedin.md#sym-xiaomiclient-xiaomiclient-isloggedin-getter-sig1)
- 调用者：[XiaomiClient.waitForScan(_:)](waitforscan.md#sym-xiaomiclient-xiaomiclient-waitforscan-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.collectDevices(region:homes:)"]
    N0 --> THIS
    N1["XiaomiClient.devices()"]
    N1 --> THIS
    N2["XiaomiClient.isLoggedIn"]
    N2 --> THIS
    N3["XiaomiClient.waitForScan(_:)"]
    N3 --> THIS
    THIS["XiaomiClient.hasValue(_:)"]
```

**测试：** [testHasValueAndIsCodeZero · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
