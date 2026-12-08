<a id="sym-capture-captureaccumulator-init-startedat-initializer-sig1"></a>
# `CaptureAccumulator.init(startedAt:)`

**签名：** `public init(startedAt: Date? = nil)`<br>
**源码：** [Capture.swift:236–236](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L236-L236)

**职责：** 初始化累加器，可指定相对起点对应日期。
**结果：** startedAt 赋给 firstSampleAt。
**状态 / 副作用：** 初始化值。
**边界：** nil 时由首个 add 设定原点。
