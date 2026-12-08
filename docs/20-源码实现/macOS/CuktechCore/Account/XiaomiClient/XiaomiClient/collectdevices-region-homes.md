<a id="sym-xiaomiclient-xiaomiclient-collectdevices-region-homes-method-sig1"></a>
# `XiaomiClient.collectDevices(region:homes:)`

**签名：** `private func collectDevices(region: String, homes: JSONValue) async throws -> [RawDevice]`<br>
**源码：** [XiaomiClient.swift:490–528](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L490-L528)

**职责：** 逐家庭请求设备并去重。
**结果：** 读取 homelist；构造 owner/id payload；请求并跳过普通失败；提取设备并按非空 did 去重、标注候选。
**状态 / 副作用：** 网络、临时集合、日志。
**边界：** 空 did 不去重；家庭请求串行。
**并发：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。

```mermaid
flowchart TD
    N0["读取 homelist"]
    N1["构造 owner/id payload"]
    N2["请求并跳过普通失败"]
    N3["提取设备并按非空 did 去重、标注候选"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[XiaomiClient.devices()](devices.md#sym-xiaomiclient-xiaomiclient-devices-method-sig1)
- 被调者：[JSONValue.token(_:)](../../JSONValue/JSONValue/token.md#sym-jsonvalue-jsonvalue-token-method-sig1)
- 被调者：[XiaomiClient.callApi(region:path:dataJson:)](callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)
- 被调者：[XiaomiClient.extractDeviceList(_:)](extractdevicelist.md#sym-xiaomiclient-xiaomiclient-extractdevicelist-method-sig1)
- 被调者：[XiaomiClient.hasValue(_:)](hasvalue.md#sym-xiaomiclient-xiaomiclient-hasvalue-method-sig1)
- 被调者：[XiaomiClient.isCodeZero(_:)](iscodezero.md#sym-xiaomiclient-xiaomiclient-iscodezero-method-sig1)
- 被调者：[XiaomiClient.isCuktech(_:)](iscuktech.md#sym-xiaomiclient-xiaomiclient-iscuktech-method-sig1)
- 被调者：[XiaomiClient.log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)
- 被调者：[XiaomiClient.looksBle(_:)](looksble.md#sym-xiaomiclient-xiaomiclient-looksble-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.devices()"]
    N0 --> THIS
    N1["JSONValue.token(_:)"]
    THIS --> N1
    N2["XiaomiClient.callApi(region:path:dataJson:)"]
    THIS --> N2
    N3["XiaomiClient.extractDeviceList(_:)"]
    THIS --> N3
    N4["XiaomiClient.hasValue(_:)"]
    THIS --> N4
    N5["XiaomiClient.isCodeZero(_:)"]
    THIS --> N5
    N6["XiaomiClient.isCuktech(_:)"]
    THIS --> N6
    N7["XiaomiClient.log(_:)"]
    THIS --> N7
    N8["XiaomiClient.looksBle(_:)"]
    THIS --> N8
    THIS["XiaomiClient.collectDevices(region:homes:)"]
```
