<a id="sym-devicesession-devicesession-runcapture-session-port-onupdate-method-sig1"></a>
# `DeviceSession.runCapture(session:port:onUpdate:)`

**签名：** `private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async`<br>
**源码：** [DeviceSession.swift:611–717](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L611-L717)

**职责：** 逐秒读取四口并累计结果，依静默/无负载/断连/取消结束。
**结果：** async无返回值；单口错误只记日志，结束原因写入结果。
**状态 / 副作用：** 更新四口快照/累计器，最终回调结果；自身不写文件。
**边界：** 30秒无数据或有效负载结束；取消标stopped；连接换代终止；合并乘客不当作独立负载。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["建四累加器"]
    N1["检查30秒无读数/负载与连接"]
    N2["每口锁内GET PIID1..4 timeout2"]
    N3["合并snapshot并累计时间/功率"]
    N4["触发snapshot/onUpdate"]
    N5["按绝对1秒时刻sleep且不补采"]
    N6["收尾清任务/端口、构建四结果并await onFinish"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

## 闭包
[简单闭包锚点](runcapture-session-port-onupdate/closures.md)
- [let-msg-try-await-withtransactionlock-urgent-false](runcapture-session-port-onupdate/closures/let-msg-try-await-withtransactionlock-urgent-fal.md#sym-devicesession-devicesession-runcapture-session-port-onupdate-closure-let-msg-try-await-withtransactionlock-urgent-false-closure-sig1)

## 相关实现
- 调用者：[DeviceSession.startCapture(port:onUpdate:)](startcapture-port-onupdate.md#sym-devicesession-devicesession-startcapture-port-onupdate-method-sig1)
- 被调者：[DeviceSession.log(_:)](log.md#sym-devicesession-devicesession-log-method-sig1)
- 被调者：[DeviceSession.runCapture(session:port:onUpdate:).closure@let-msg-try-await-withtransactionlock-urgent-false](runcapture-session-port-onupdate/closures/let-msg-try-await-withtransactionlock-urgent-fal.md#sym-devicesession-devicesession-runcapture-session-port-onupdate-closure-let-msg-try-await-withtransactionlock-urgent-false-closure-sig1)
- 被调者：[DeviceSession.runCapture(session:port:onUpdate:).closure@let-results-0-4-map](runcapture-session-port-onupdate/closures.md#sym-devicesession-devicesession-runcapture-session-port-onupdate-closure-let-results-0-4-map-closure-sig1)
- 被调者：[DeviceSession.runCapture(session:port:onUpdate:).closure@log-capture-results-map-0-po](runcapture-session-port-onupdate/closures.md#sym-devicesession-devicesession-runcapture-session-port-onupdate-closure-log-capture-results-map-0-po-closure-sig1)
- 被调者：[DeviceSession.runCapture(session:port:onUpdate:).closure@var-accumulators-0-4-map](runcapture-session-port-onupdate/closures.md#sym-devicesession-devicesession-runcapture-session-port-onupdate-closure-var-accumulators-0-4-map-closure-sig1)
- 被调者：[DeviceSession.withTransactionLock](withtransactionlock.md#sym-devicesession-devicesession-withtransactionlock-method-sig1)
- 被调者：[PortData.parse(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/parse.md#sym-miotcodec-portdata-parse-method-sig1)
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.startCapture(port:onUpdate:)"]
    N0 --> THIS
    N1["DeviceSession.log(_:)"]
    THIS --> N1
    N2["DeviceSession.withTransactionLock"]
    THIS --> N2
    N3["PortData.parse(_:)"]
    THIS --> N3
    N4["PortData.portName(_:)"]
    THIS --> N4
    THIS["DeviceSession.runCapture(session:port:onUpdate:)"]
```

**需求：** [R-11](../../../../../../10-需求/产品需求索引.md)
