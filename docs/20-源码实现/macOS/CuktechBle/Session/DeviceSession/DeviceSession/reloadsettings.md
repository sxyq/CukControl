<a id="sym-devicesession-devicesession-reloadsettings-method-sig1"></a>
# `DeviceSession.reloadSettings()`

**签名：** `public func reloadSettings() async -> DeviceSettings`<br>
**源码：** [DeviceSession.swift:431–478](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L431-L478)

**职责：** 顺序读取设置；不可读项目保持nil。
**结果：** async返回DeviceSettings；无session或事务失败时返回既有缓存。
**状态 / 副作用：** 成功时替换deviceSettings并记日志。
**边界：** 单项失败转nil；session替换保留旧缓存。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["urgent锁中GET PIID6、19、20、15、13、21、9..12、17、18"]
    N1["映射成功项、拆协商值、加时间戳"]
    N2["session仍同一时保存并记摘要"]
    N0 --> N1
    N1 --> N2
```

## 闭包
[简单闭包锚点](reloadsettings/closures.md)
- [let-loaded-devicesettings-try-await-withtransactionlock-urgent-true](reloadsettings/closures/let-loaded-devicesettings-try-await-withtransact.md#sym-devicesession-devicesession-reloadsettings-closure-let-loaded-devicesettings-try-await-withtransactionlock-urgent-true-closure-sig1)

## 相关实现
- 被调者：[DeviceSession.log(_:)](log.md#sym-devicesession-devicesession-log-method-sig1)
- 被调者：[DeviceSession.optText](opttext.md#sym-devicesession-devicesession-opttext-method-sig1)
- 被调者：[DeviceSession.reloadSettings().closure@let-loaded-devicesettings-try-await-withtransactionlock-urgent-true](reloadsettings/closures/let-loaded-devicesettings-try-await-withtransact.md#sym-devicesession-devicesession-reloadsettings-closure-let-loaded-devicesettings-try-await-withtransactionlock-urgent-true-closure-sig1)
- 被调者：[DeviceSession.reloadSettings().closure@out-countdowns-map-optt](reloadsettings/closures.md#sym-devicesession-devicesession-reloadsettings-closure-out-countdowns-map-optt-closure-sig1)
- 被调者：[DeviceSession.reloadSettings().closure@out-protocolflags-map-stri](reloadsettings/closures.md#sym-devicesession-devicesession-reloadsettings-closure-out-protocolflags-map-stri-closure-sig1)
- 被调者：[DeviceSession.withTransactionLock](withtransactionlock.md#sym-devicesession-devicesession-withtransactionlock-method-sig1)
- 被调者：[Negotiation.split(_:)](../../../../CuktechCore/Device/DeviceSettings/Negotiation/split.md#sym-devicesettings-negotiation-split-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.log(_:)"]
    THIS --> N0
    N1["DeviceSession.optText"]
    THIS --> N1
    N2["DeviceSession.withTransactionLock"]
    THIS --> N2
    N3["Negotiation.split(_:)"]
    THIS --> N3
    THIS["DeviceSession.reloadSettings()"]
```

**需求：** [R-08](../../../../../../10-需求/产品需求索引.md)
