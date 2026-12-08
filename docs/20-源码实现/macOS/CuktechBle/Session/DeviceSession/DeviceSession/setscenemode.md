<a id="sym-devicesession-devicesession-setscenemode-method-sig1"></a>
# `DeviceSession.setSceneMode(_:)`

**签名：** `public func setSceneMode(_ mode: Int) async throws`<br>
**源码：** [DeviceSession.swift:395–420](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L395-L420)

**职责：** 设置1..4场景并读取固件实际接受值。
**状态 / 副作用：** 更新sceneMode并触发快照。
**边界：** mode仅1..4；会话变化取消。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["验证范围/session"]
    N1["增加urgent/revision并defer"]
    N2["锁内SET PIID5、GET PIID5"]
    N3["更新snapshot并比较回读"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [try-await-withtransactionlock-urgent-true](setscenemode/closures/try-await-withtransactionlock-urgent-true.md#sym-devicesession-devicesession-setscenemode-closure-try-await-withtransactionlock-urgent-true-closure-sig1)

## 相关实现
- 被调者：[DeviceSession.setSceneMode(_:).closure@try-await-withtransactionlock-urgent-true](setscenemode/closures/try-await-withtransactionlock-urgent-true.md#sym-devicesession-devicesession-setscenemode-closure-try-await-withtransactionlock-urgent-true-closure-sig1)
- 被调者：[DeviceSession.withTransactionLock](withtransactionlock.md#sym-devicesession-devicesession-withtransactionlock-method-sig1)

**需求：** [R-07](../../../../../../10-需求/产品需求索引.md)
