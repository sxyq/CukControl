<a id="sym-xiaomiclient-xiaomiclient-log-method-sig1"></a>
# `XiaomiClient.log(_:)`

**签名：** `private func log(_ text: String)`<br>
**源码：** [XiaomiClient.swift:150–152](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L150-L152)

**职责：** 添加 [mi] 前缀并调用 logger。

**流程：** 拼接后同步调用闭包。
**状态 / 副作用：** logger 副作用。
**边界：** 由注入闭包决定。
**并发：** 同步 actor 隔离实现。

## 相关实现
- 调用者：[XiaomiClient.buildDevice(_:region:)](builddevice-region.md#sym-xiaomiclient-xiaomiclient-builddevice-region-method-sig1)
- 调用者：[XiaomiClient.callApi(region:path:dataJson:)](callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)
- 调用者：[XiaomiClient.collectDevices(region:homes:)](collectdevices-region-homes.md#sym-xiaomiclient-xiaomiclient-collectdevices-region-homes-method-sig1)
- 调用者：[XiaomiClient.devices()](devices.md#sym-xiaomiclient-xiaomiclient-devices-method-sig1)
- 调用者：[XiaomiClient.downloadQrImage(_:)](downloadqrimage.md#sym-xiaomiclient-xiaomiclient-downloadqrimage-method-sig1)
- 调用者：[XiaomiClient.fetchBeaconKeyToken(region:did:)](fetchbeaconkeytoken-region-did.md#sym-xiaomiclient-xiaomiclient-fetchbeaconkeytoken-region-did-method-sig1)
- 调用者：[XiaomiClient.finishLogin(_:)](finishlogin.md#sym-xiaomiclient-xiaomiclient-finishlogin-method-sig1)
- 调用者：[XiaomiClient.followLocation(_:)](followlocation.md#sym-xiaomiclient-xiaomiclient-followlocation-method-sig1)
- 调用者：[XiaomiClient.loadSession(from:)](loadsession-from.md#sym-xiaomiclient-xiaomiclient-loadsession-from-method-sig1)
- 调用者：[XiaomiClient.pickRegion()](pickregion.md#sym-xiaomiclient-xiaomiclient-pickregion-method-sig1)
- 调用者：[XiaomiClient.requestQr()](requestqr.md#sym-xiaomiclient-xiaomiclient-requestqr-method-sig1)
- 调用者：[XiaomiClient.saveSession(to:)](savesession-to.md#sym-xiaomiclient-xiaomiclient-savesession-to-method-sig1)
- 调用者：[XiaomiClient.waitForScan(_:)](waitforscan.md#sym-xiaomiclient-xiaomiclient-waitforscan-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.buildDevice(_:region:)"]
    N0 --> THIS
    N1["XiaomiClient.callApi(region:path:dataJson:)"]
    N1 --> THIS
    N2["XiaomiClient.collectDevices(region:homes:)"]
    N2 --> THIS
    N3["XiaomiClient.devices()"]
    N3 --> THIS
    N4["XiaomiClient.downloadQrImage(_:)"]
    N4 --> THIS
    N5["XiaomiClient.fetchBeaconKeyToken(region:did:)"]
    N5 --> THIS
    N6["XiaomiClient.finishLogin(_:)"]
    N6 --> THIS
    N7["XiaomiClient.followLocation(_:)"]
    N7 --> THIS
    N8["XiaomiClient.loadSession(from:)"]
    N8 --> THIS
    N9["XiaomiClient.pickRegion()"]
    N9 --> THIS
    N10["XiaomiClient.requestQr()"]
    N10 --> THIS
    N11["XiaomiClient.saveSession(to:)"]
    N11 --> THIS
    N12["XiaomiClient.waitForScan(_:)"]
    N12 --> THIS
    THIS["XiaomiClient.log(_:)"]
```

**测试：** [testLoginThenListDevices · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
