<a id="sym-models-devicesnapshot-mergedowner-getter-sig1"></a>
# `DeviceSnapshot.mergedOwner`

**签名：** `public var mergedOwner: Int { get }`<br>
**源码：** [Models.swift:162–170](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L162-L170)

**职责：** 选择合并计量值的代表端口。
**结果：** C3 工作优先返回 3；否则 A 工作返回 4；都不工作返回 3。；CSV 返回语义：Void (implicit)

**流程：** 顺序检查 C3、A，最后取默认 C3。
**边界：** 默认值为 C3 即使当前无数据。

## 相关实现
- 被调者：[DeviceSnapshot.isWorking(_:)](isworking.md#sym-models-devicesnapshot-isworking-method-sig1)
- 被调者：[DeviceSnapshot.slot(at:)](slot-at.md#sym-models-devicesnapshot-slot-at-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSnapshot.isWorking(_:)"]
    THIS --> N0
    N1["DeviceSnapshot.slot(at:)"]
    THIS --> N1
    THIS["DeviceSnapshot.mergedOwner"]
```
