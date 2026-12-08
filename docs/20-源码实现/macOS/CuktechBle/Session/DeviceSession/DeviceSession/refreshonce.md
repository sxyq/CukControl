<a id="sym-devicesession-devicesession-refreshonce-method-sig1"></a>
# `DeviceSession.refreshOnce()`

**签名：** `private func refreshOnce() async throws`<br>
**源码：** [DeviceSession.swift:249–310](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L249-L310)

**职责：** 串行读取开关、模式及四口数据并发布快照。
**状态 / 副作用：** 更新开关/模式/四口/时间并通知。
**边界：** urgent操作中止本轮；revision或session变化时丢弃结果。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["记录revision与采样时间"]
    N1["依序GET PIID16、5、1..4"]
    N2["各项前检查urgent/session"]
    N3["解析数据"]
    N4["合并并发push"]
    N5["revision/session未变时保存快照"]
    N6["全部无应答且无push抛timeout"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

## 闭包
- [if-let-m-try-await-withtransactionlock-urgent-false](refreshonce/closures/if-let-m-try-await-withtransactionlock-urgent-fa-1.md#sym-devicesession-devicesession-refreshonce-closure-if-let-m-try-await-withtransactionlock-urgent-false-closure-sig1)
- [if-let-m-try-await-withtransactionlock-urgent-false](refreshonce/closures/if-let-m-try-await-withtransactionlock-urgent-fa-2.md#sym-devicesession-devicesession-refreshonce-closure-if-let-m-try-await-withtransactionlock-urgent-false-closure-sig2)
- [if-let-m-try-await-withtransactionlock-urgent-false](refreshonce/closures/if-let-m-try-await-withtransactionlock-urgent-fa-3.md#sym-devicesession-devicesession-refreshonce-closure-if-let-m-try-await-withtransactionlock-urgent-false-closure-sig3)

## 相关实现
- 调用者：[DeviceSession.start()](start.md#sym-devicesession-devicesession-start-method-sig1)
- 被调者：[DeviceSession.refreshOnce().closure@if-let-m-try-await-withtransactionlock-urgent-false](refreshonce/closures/if-let-m-try-await-withtransactionlock-urgent-fa-1.md#sym-devicesession-devicesession-refreshonce-closure-if-let-m-try-await-withtransactionlock-urgent-false-closure-sig1)
- 被调者：[DeviceSession.refreshOnce().closure@if-let-m-try-await-withtransactionlock-urgent-false](refreshonce/closures/if-let-m-try-await-withtransactionlock-urgent-fa-2.md#sym-devicesession-devicesession-refreshonce-closure-if-let-m-try-await-withtransactionlock-urgent-false-closure-sig2)
- 被调者：[DeviceSession.refreshOnce().closure@if-let-m-try-await-withtransactionlock-urgent-false](refreshonce/closures/if-let-m-try-await-withtransactionlock-urgent-fa-3.md#sym-devicesession-devicesession-refreshonce-closure-if-let-m-try-await-withtransactionlock-urgent-false-closure-sig3)
- 被调者：[DeviceSession.withTransactionLock](withtransactionlock.md#sym-devicesession-devicesession-withtransactionlock-method-sig1)
- 被调者：[PortData.parse(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/parse.md#sym-miotcodec-portdata-parse-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.start()"]
    N0 --> THIS
    N1["DeviceSession.withTransactionLock"]
    THIS --> N1
    N2["PortData.parse(_:)"]
    THIS --> N2
    THIS["DeviceSession.refreshOnce()"]
```

**需求：** [R-05](../../../../../../10-需求/产品需求索引.md)
