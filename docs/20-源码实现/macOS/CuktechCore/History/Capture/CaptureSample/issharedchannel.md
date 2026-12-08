<a id="sym-capture-capturesample-issharedchannel-getter-sig1"></a>
# `CaptureSample.isSharedChannel`

**签名：** `public var isSharedChannel: Bool { get }`<br>
**源码：** [Capture.swift:45–45](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L45-L45)

**职责：** 识别共用通道样本。
**结果：** state==0x11 或 sharedPassenger==true。
**边界：** 任一成立为 true；O(1)。
