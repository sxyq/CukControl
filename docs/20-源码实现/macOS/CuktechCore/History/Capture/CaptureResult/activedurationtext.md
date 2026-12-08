<a id="sym-capture-captureresult-activedurationtext-getter-sig1"></a>
# `CaptureResult.activeDurationText`

**签名：** `public var activeDurationText: String { get }`<br>
**源码：** [Capture.swift:485–485](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L485-L485)

**职责：** 格式化有效带载时长。
**结果：** 调用 duration(activeSeconds)。
**状态 / 副作用：** 字符串分配。
**边界：** 输出文案沿用 duration。

## 相关实现
- 被调者：[CaptureResult.duration(_:)](duration.md#sym-capture-captureresult-duration-method-sig1)
