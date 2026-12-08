<a id="sym-models-devicesnapshot-totalcolor-getter-sig1"></a>
# `DeviceSnapshot.totalColor`

**签名：** `public var totalColor: RGB { get }`<br>
**源码：** [Models.swift:214–214](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L214-L214)

**职责：** 生成总功率状态色。
**结果：** RGB。；CSV 返回语义：Void (implicit)

**流程：** 调用 WattStyle.total(totalWatts)。
**状态 / 副作用：** 无外部副作用。
**边界：** 阈值继承 WattStyle.total。

## 相关实现
- 被调者：[WattStyle.total(_:)](../WattStyle/total.md#sym-models-wattstyle-total-method-sig1)
