<a id="sym-cbmiblelink-cbmiblelink-readcharnames-method-sig1"></a>
# `CBMibleLink.readCharNames()`

**签名：** `private func readCharNames() -> String`<br>
**源码：** [CBMibleLink.swift:541–544](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L541-L544)

**职责：** 读取 chars，按 channel rawValue 排序并映射友好名称。
**结果：** 不抛Swift错误；返回String。
**状态 / 副作用：** 只读字段：lock, chars。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
- [return-chars-keys-sorted](readcharnames/closures/return-chars-keys-sorted.md#sym-cbmiblelink-cbmiblelink-readcharnames-closure-return-chars-keys-sorted-closure-sig1)
- [return-chars-keys-sorted-0-rawvalue-1-rawvalue-map](readcharnames/closures/return-chars-keys-sorted-0-rawvalue-1-rawvalue-m.md#sym-cbmiblelink-cbmiblelink-readcharnames-closure-return-chars-keys-sorted-0-rawvalue-1-rawvalue-map-closure-sig1)

## 相关实现
- 调用者：[CBMibleLink.finishConnect(_:generation:)](finishconnect-generation.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-method-sig1)
- 被调者：[CBMibleLink.name(of:)](name-of.md#sym-cbmiblelink-cbmiblelink-name-of-method-sig1)
- 被调者：[CBMibleLink.readCharNames().closure@return-chars-keys-sorted](readcharnames/closures/return-chars-keys-sorted.md#sym-cbmiblelink-cbmiblelink-readcharnames-closure-return-chars-keys-sorted-closure-sig1)
- 被调者：[CBMibleLink.readCharNames().closure@return-chars-keys-sorted-0-rawvalue-1-rawvalue-map](readcharnames/closures/return-chars-keys-sorted-0-rawvalue-1-rawvalue-m.md#sym-cbmiblelink-cbmiblelink-readcharnames-closure-return-chars-keys-sorted-0-rawvalue-1-rawvalue-map-closure-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.finishConnect(_:generation:)"]
    N0 --> THIS
    N1["CBMibleLink.name(of:)"]
    THIS --> N1
    THIS["CBMibleLink.readCharNames()"]
```
