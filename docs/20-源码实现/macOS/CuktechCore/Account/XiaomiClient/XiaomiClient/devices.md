<a id="sym-xiaomiclient-xiaomiclient-devices-method-sig1"></a>
# `XiaomiClient.devices()`

**签名：** `public func devices() async throws -> [MiDevice]`<br>
**源码：** [XiaomiClient.swift:423–462](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L423-L462)

**职责：** 探测区域并生成设备清单。
**结果：** 校验会话；必要时恢复 token；pickRegion/collectDevices；优先构造候选设备；取消检查；按品牌/token/名称排序。
**状态 / 副作用：** 网络、server/Cookie、日志。
**边界：** 缺登录/location 或全部区域失败抛错；设备处理串行。
**并发：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。

```mermaid
flowchart TD
    N0["校验会话"]
    N1["必要时恢复 token"]
    N2["pickRegion/collectDevices"]
    N3["优先构造候选设备"]
    N4["取消检查"]
    N5["按品牌/token/名称排序"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
[简单闭包锚点](devices/closures.md)
- [return-result-sorted](devices/closures/return-result-sorted.md#sym-xiaomiclient-xiaomiclient-devices-closure-return-result-sorted-closure-sig1)

## 相关实现
- 被调者：[XiaomiClient.buildDevice(_:region:)](builddevice-region.md#sym-xiaomiclient-xiaomiclient-builddevice-region-method-sig1)
- 被调者：[XiaomiClient.collectDevices(region:homes:)](collectdevices-region-homes.md#sym-xiaomiclient-xiaomiclient-collectdevices-region-homes-method-sig1)
- 被调者：[XiaomiClient.cookie(_:)](cookie.md#sym-xiaomiclient-xiaomiclient-cookie-method-sig1)
- 被调者：[XiaomiClient.devices().closure@let-priority-raws-filter](devices/closures.md#sym-xiaomiclient-xiaomiclient-devices-closure-let-priority-raws-filter-closure-sig1)
- 被调者：[XiaomiClient.devices().closure@let-rest-raws-filter](devices/closures.md#sym-xiaomiclient-xiaomiclient-devices-closure-let-rest-raws-filter-closure-sig1)
- 被调者：[XiaomiClient.devices().closure@return-result-sorted](devices/closures/return-result-sorted.md#sym-xiaomiclient-xiaomiclient-devices-closure-return-result-sorted-closure-sig1)
- 被调者：[XiaomiClient.followLocation(_:)](followlocation.md#sym-xiaomiclient-xiaomiclient-followlocation-method-sig1)
- 被调者：[XiaomiClient.hasValue(_:)](hasvalue.md#sym-xiaomiclient-xiaomiclient-hasvalue-method-sig1)
- 被调者：[XiaomiClient.log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)
- 被调者：[XiaomiClient.pickRegion()](pickregion.md#sym-xiaomiclient-xiaomiclient-pickregion-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.buildDevice(_:region:)"]
    THIS --> N0
    N1["XiaomiClient.collectDevices(region:homes:)"]
    THIS --> N1
    N2["XiaomiClient.cookie(_:)"]
    THIS --> N2
    N3["XiaomiClient.followLocation(_:)"]
    THIS --> N3
    N4["XiaomiClient.hasValue(_:)"]
    THIS --> N4
    N5["XiaomiClient.log(_:)"]
    THIS --> N5
    N6["XiaomiClient.pickRegion()"]
    THIS --> N6
    THIS["XiaomiClient.devices()"]
```

**需求：** [R-02](../../../../../../10-需求/产品需求索引.md)
