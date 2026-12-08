<a id="sym-cbmiblelink-cbmiblelink-readnotifyerror-method-sig1"></a>
# `CBMibleLink.readNotifyError(_:)`

**签名：** `private func readNotifyError(_ ch: MibleChannel) -> String?`<br>
**源码：** [CBMibleLink.swift:517–517](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L517-L517)

**职责：** 在NSLock内取出并删除channel对应的notifyErrors。
**结果：** String?；不抛错；读取同时清除错误记录。
**状态 / 副作用：** 写入/清理字段：notifyErrors。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink.subscribe(_:)](subscribe.md#sym-cbmiblelink-cbmiblelink-subscribe-method-sig1)
- 调用者：[CBMibleLink.unsubscribe(_:)](unsubscribe.md#sym-cbmiblelink-cbmiblelink-unsubscribe-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.subscribe(_:)"]
    N0 --> THIS
    N1["CBMibleLink.unsubscribe(_:)"]
    N1 --> THIS
    THIS["CBMibleLink.readNotifyError(_:)"]
```
