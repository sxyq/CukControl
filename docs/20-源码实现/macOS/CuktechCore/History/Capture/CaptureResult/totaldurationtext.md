<a id="sym-capture-captureresult-totaldurationtext-getter-sig1"></a>
# `CaptureResult.totalDurationText`

**签名：** `public var totalDurationText: String { get }`<br>
**源码：** [Capture.swift:486–486](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L486-L486)

**职责：** 格式化总时长。
**结果：** 调用 duration(totalSeconds)。
**状态 / 副作用：** 字符串分配。
**边界：** 输出文案沿用 duration。

## 相关实现
- 被调者：[CaptureResult.duration(_:)](duration.md#sym-capture-captureresult-duration-method-sig1)
