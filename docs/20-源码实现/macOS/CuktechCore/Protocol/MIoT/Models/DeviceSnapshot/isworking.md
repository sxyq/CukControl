<a id="sym-models-devicesnapshot-isworking-method-sig1"></a>
# `DeviceSnapshot.isWorking(_:)`

**签名：** `static func isWorking(_ slot: PortSlot) -> Bool`<br>
**源码：** [Models.swift:144–146](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L144-L146)

**职责：** 判定端口是否应计入当前工作读数。
**结果：** enabled && hasData && !idle。；CSV 返回语义：Bool

**流程：** 依序组合三条件。
**边界：** 任一条件 false 即不工作。

## 相关实现
- 调用者：[DeviceSnapshot.mergedOwner](mergedowner.md#sym-models-devicesnapshot-mergedowner-getter-sig1)
- 调用者：[DeviceSnapshot.totalWatts](totalwatts.md#sym-models-devicesnapshot-totalwatts-getter-sig1)

```mermaid
flowchart LR
    N0["DeviceSnapshot.mergedOwner"]
    N0 --> THIS
    N1["DeviceSnapshot.totalWatts"]
    N1 --> THIS
    THIS["DeviceSnapshot.isWorking(_:)"]
```
