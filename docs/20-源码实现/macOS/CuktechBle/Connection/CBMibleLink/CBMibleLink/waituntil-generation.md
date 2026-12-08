<a id="sym-cbmiblelink-cbmiblelink-waituntil-generation-method-sig1"></a>
# `CBMibleLink.waitUntil(_:generation:_:)`

**签名：** `private func waitUntil(_ seconds: TimeInterval, generation: UInt64? = nil, _ cond: @escaping () -> Bool) async throws`<br>
**源码：** [CBMibleLink.swift:546–556](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L546-L556)

**职责：** 以 systemUptime 截止，每 20ms 查 task cancellation、generation 与条件；到期抛 timeout。
**结果：** 条件未满足抛timeout；Task取消或代次变化抛CancellationError。
**状态 / 副作用：** 无共享状态读写。
**边界：** 源码分支：while ProcessInfo.processInfo.systemUptime < deadline {；if let generation, readConnectionGeneration() != generation { throw CancellationError() }；if cond() { return }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink.connect(mac:scanTimeout:)](connect-mac-scantimeout.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-method-sig1)
- 调用者：[CBMibleLink.dropStaleConnection()](dropstaleconnection.md#sym-cbmiblelink-cbmiblelink-dropstaleconnection-method-sig1)
- 调用者：[CBMibleLink.finishConnect(_:generation:)](finishconnect-generation.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-method-sig1)
- 调用者：[CBMibleLink.readFirmware(timeout:)](readfirmware-timeout.md#sym-cbmiblelink-cbmiblelink-readfirmware-timeout-method-sig1)
- 调用者：[CBMibleLink.subscribe(_:)](subscribe.md#sym-cbmiblelink-cbmiblelink-subscribe-method-sig1)
- 调用者：[CBMibleLink.unsubscribe(_:)](unsubscribe.md#sym-cbmiblelink-cbmiblelink-unsubscribe-method-sig1)
- 调用者：[CBMibleLink.write(_:_:)](write.md#sym-cbmiblelink-cbmiblelink-write-method-sig1)
- 被调者：[CBMibleLink.readConnectionGeneration()](readconnectiongeneration.md#sym-cbmiblelink-cbmiblelink-readconnectiongeneration-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.connect(mac:scanTimeout:)"]
    N0 --> THIS
    N1["CBMibleLink.dropStaleConnection()"]
    N1 --> THIS
    N2["CBMibleLink.finishConnect(_:generation:)"]
    N2 --> THIS
    N3["CBMibleLink.readFirmware(timeout:)"]
    N3 --> THIS
    N4["CBMibleLink.subscribe(_:)"]
    N4 --> THIS
    N5["CBMibleLink.unsubscribe(_:)"]
    N5 --> THIS
    N6["CBMibleLink.write(_:_:)"]
    N6 --> THIS
    N7["CBMibleLink.readConnectionGeneration()"]
    THIS --> N7
    THIS["CBMibleLink.waitUntil(_:generation:_:)"]
```
