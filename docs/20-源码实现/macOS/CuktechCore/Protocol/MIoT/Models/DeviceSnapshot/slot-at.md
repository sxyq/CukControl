<a id="sym-models-devicesnapshot-slot-at-method-sig1"></a>
# `DeviceSnapshot.slot(at:)`

**签名：** `private func slot(at portIndex: Int) -> PortSlot?`<br>
**源码：** [Models.swift:149–151](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L149-L151)

**职责：** 按 1-based 索引查槽，容忍数组重排。
**结果：** 首个匹配槽或 nil；不抛错。；CSV 返回语义：PortSlot?

**流程：** 调用 ports.first(where:)。
**边界：** 缺索引返回 nil。

## 闭包
[简单闭包锚点](slot-at/closures.md)

## 相关实现
- 调用者：[DeviceSnapshot.mergedOwner](mergedowner.md#sym-models-devicesnapshot-mergedowner-getter-sig1)
- 调用者：[DeviceSnapshot.pairMerged](pairmerged.md#sym-models-devicesnapshot-pairmerged-getter-sig1)
- 被调者：[DeviceSnapshot.slot(at:).closure@ports-first](slot-at/closures.md#sym-models-devicesnapshot-slot-at-closure-ports-first-closure-sig1)

```mermaid
flowchart LR
    N0["DeviceSnapshot.mergedOwner"]
    N0 --> THIS
    N1["DeviceSnapshot.pairMerged"]
    N1 --> THIS
    THIS["DeviceSnapshot.slot(at:)"]
```

**测试：** [testIdlePortDetail · ModelsTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/ModelsTests.swift)
