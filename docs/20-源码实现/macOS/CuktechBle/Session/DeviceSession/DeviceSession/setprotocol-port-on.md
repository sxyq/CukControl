<a id="sym-devicesession-devicesession-setprotocol-port-on-method-sig1"></a>
# `DeviceSession.setProtocol(_:port:on:)`

**签名：** `public func setProtocol(_ cap: ProtocolCap, port: Int, on: Bool) async throws`<br>
**源码：** [DeviceSession.swift:512–548](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L512-L548)

**职责：** 对PIID21掩码单一能力位读改写并验证。
**状态 / 副作用：** 更新protocolFlags及日志。
**边界：** 绝不以0代替未读到的初值。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["取cap.bit"]
    N1["urgent计数加一并defer"]
    N2["GET基线"]
    N3["无基线拒绝写"]
    N4["改一位"]
    N5["SET、GET"]
    N6["更新protocolFlags并比较"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

## 闭包
- [try-await-withtransactionlock-urgent-true](setprotocol-port-on/closures/try-await-withtransactionlock-urgent-true.md#sym-devicesession-devicesession-setprotocol-port-on-closure-try-await-withtransactionlock-urgent-true-closure-sig1)

## 相关实现
- 被调者：[DeviceSession.log(_:)](log.md#sym-devicesession-devicesession-log-method-sig1)
- 被调者：[DeviceSession.setProtocol(_:port:on:).closure@try-await-withtransactionlock-urgent-true](setprotocol-port-on/closures/try-await-withtransactionlock-urgent-true.md#sym-devicesession-devicesession-setprotocol-port-on-closure-try-await-withtransactionlock-urgent-true-closure-sig1)
- 被调者：[DeviceSession.withTransactionLock](withtransactionlock.md#sym-devicesession-devicesession-withtransactionlock-method-sig1)
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.log(_:)"]
    THIS --> N0
    N1["DeviceSession.withTransactionLock"]
    THIS --> N1
    N2["PortData.portName(_:)"]
    THIS --> N2
    THIS["DeviceSession.setProtocol(_:port:on:)"]
```

**需求：** [R-08](../../../../../../10-需求/产品需求索引.md)
