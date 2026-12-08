<a id="sym-models-devicesnapshot-pairmerged-getter-sig1"></a>
# `DeviceSnapshot.pairMerged`

**签名：** `public var pairMerged: Bool { get }`<br>
**源码：** [Models.swift:153–159](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L153-L159)

**职责：** 判断 C3/A 是否共享计量通道。
**结果：** 任一有效端口 state=0x11 返回 true。；CSV 返回语义：Void (implicit)

**流程：** 分别取槽；检查两侧启用、已读及 state。
**边界：** disabled 或未读不会单独触发合并。

## 相关实现
- 被调者：[DeviceSnapshot.slot(at:)](slot-at.md#sym-models-devicesnapshot-slot-at-method-sig1)
