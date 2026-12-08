<a id="sym-models-devicesnapshot-totaltext-getter-sig1"></a>
# `DeviceSnapshot.totalText`

**签名：** `public var totalText: String { get }`<br>
**源码：** [Models.swift:213–213](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L213-L213)

**职责：** 生成总功率文本。
**结果：** 含 W 的 String。；CSV 返回语义：Void (implicit)

**流程：** 调用 WattStyle.text(totalWatts)。
**状态 / 副作用：** 分配字符串。
**边界：** 格式继承 WattStyle.format 阈值。

## 相关实现
- 被调者：[WattStyle.text(_:)](../WattStyle/text.md#sym-models-wattstyle-text-method-sig1)
