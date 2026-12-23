<a id="sym-miotcodec-portdata-parse-method-sig1"></a>
# `PortData.parse(_:)`

**签名：** `public static func parse(_ valueBytes: [UInt8]?) -> PortData?`<br>
**源码：** [MiotCodec.swift:211–214](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L211-L214)

**职责：** 从四字节端口 payload 解出状态、电流和电压。
**结果：** 严格 4 字节时返回 PortData，否则 nil。；CSV 返回语义：PortData?

**流程：** 校验数组存在且 count=4；byte2/byte3 各除以 10 转 A/V，再初始化。
**状态 / 副作用：** 分配值类型。
**边界：** 缺失或长度不等 4 返回 nil。

## 相关实现
- 调用者：[DeviceSession.handlePush(_:from:)](../../../../../CuktechBle/Session/DeviceSession/DeviceSession/handlepush-from.md#sym-devicesession-devicesession-handlepush-from-method-sig1)
- 调用者：[DeviceSession.refreshOnce()](../../../../../CuktechBle/Session/DeviceSession/DeviceSession/refreshonce.md#sym-devicesession-devicesession-refreshonce-method-sig1)
- 调用者：[DeviceSession.refreshOnce().closure@if-let-m-try-await-withtransactionlock-urgent-false](../../../../../CuktechBle/Session/DeviceSession/DeviceSession/refreshonce/closures/if-let-m-try-await-withtransactionlock-urgent-fa-3.md#sym-devicesession-devicesession-refreshonce-closure-if-let-m-try-await-withtransactionlock-urgent-false-closure-sig3)
- 调用者：[DeviceSession.runCapture(session:port:onUpdate:onFinish:)](../../../../../CuktechBle/Session/DeviceSession/DeviceSession/runcapture-session-port-onupdate-onfinish.md#sym-devicesession-devicesession-runcapture-session-port-onupdate-onfinish-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.handlePush(_:from:)"]
    N0 --> THIS
    N1["DeviceSession.refreshOnce()"]
    N1 --> THIS
    N2["DeviceSession.runCapture(session:port:onUpdate:onFinish:)"]
    N2 --> THIS
    THIS["PortData.parse(_:)"]
```
