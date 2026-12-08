<a id="sym-cbmiblelink-cbmiblelink-name-of-method-sig1"></a>
# `CBMibleLink.name(of:)`

**签名：** `private func name(of ch: MibleChannel) -> String`<br>
**源码：** [CBMibleLink.swift:563–571](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L563-L571)

**职责：** 将五个 MibleChannel 映射到固定特征名。
**结果：** 不抛Swift错误；返回String。
**状态 / 副作用：** 无共享状态读写。
**边界：** 源码分支：case .deviceInfo: return "DeviceInfo(0x001c)"；case .authCtrl: return "AuthCtrl(0x0010)"；case .authData: return "AuthData(0x0019)"。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink.readCharNames()](readcharnames.md#sym-cbmiblelink-cbmiblelink-readcharnames-method-sig1)
- 调用者：[CBMibleLink.subscribe(_:)](subscribe.md#sym-cbmiblelink-cbmiblelink-subscribe-method-sig1)
- 调用者：[CBMibleLink.write(_:_:)](write.md#sym-cbmiblelink-cbmiblelink-write-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.readCharNames()"]
    N0 --> THIS
    N1["CBMibleLink.subscribe(_:)"]
    N1 --> THIS
    N2["CBMibleLink.write(_:_:)"]
    N2 --> THIS
    THIS["CBMibleLink.name(of:)"]
```
