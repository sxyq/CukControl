<a id="sym-capture-capturesample-init-t-voltage-current-power-live-state-sharedpassenger-initializer-sig1"></a>
# `CaptureSample.init(t:voltage:current:power:live:state:sharedPassenger:)`

**签名：** `public init(t: Double, voltage: Double, current: Double, power: Double, live: Bool, state: UInt8? = nil, sharedPassenger: Bool? = nil)`<br>
**源码：** [Capture.swift:34–43](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L34-L43)

**职责：** 保存采样时间、V/A/W、带载与可选状态。
**结果：** 逐字段赋值；maximumInterval 用默认无穷值。
**状态 / 副作用：** 只初始化值。
**边界：** t 为相对秒；不验证输入。
