<a id="sym-capturearchiveview-capturearchiveentry-timerange-getter-sig1"></a>
# `CaptureArchiveEntry.timeRange`

**签名：** `var timeRange: String { get }`<br>
**源码：** [CaptureArchiveView.swift:12–16](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#L12-L16)

**职责：** 开始时间固定显示时分秒；结束时间由 Calendar.current.isDate(_:inSameDayAs:) 判定，同日仅显示时分秒，跨日增加日期。
**结果：** Void (implicit)
