<a id="sym-models-devicesnapshot-ismergedpassenger-method-sig1"></a>
# `DeviceSnapshot.isMergedPassenger(_:)`

**签名：** `public func isMergedPassenger(_ slot: PortSlot) -> Bool`<br>
**源码：** [Models.swift:173–177](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L173-L177)

**职责：** 识别应显示为共用通道乘客的行。
**结果：** pair 合并且 index 为 3/4 且非 owner 时 true。；CSV 返回语义：Bool

**流程：** 检查 pairMerged、端口是否在组合、是否非 owner。
**边界：** 非 C3/A 或未合并返回 false。

## 相关实现
- 调用者：[DeviceSnapshot.rowDetail(_:)](rowdetail.md#sym-models-devicesnapshot-rowdetail-method-sig1)
- 调用者：[DeviceSnapshot.rowWattsText(_:)](rowwattstext.md#sym-models-devicesnapshot-rowwattstext-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSnapshot.rowDetail(_:)"]
    N0 --> THIS
    N1["DeviceSnapshot.rowWattsText(_:)"]
    N1 --> THIS
    THIS["DeviceSnapshot.isMergedPassenger(_:)"]
```
