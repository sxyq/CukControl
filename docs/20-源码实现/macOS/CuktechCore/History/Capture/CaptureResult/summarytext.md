<a id="sym-capture-captureresult-summarytext-getter-sig1"></a>
# `CaptureResult.summaryText`

**签名：** `public var summaryText: String { get }`<br>
**源码：** [Capture.swift:523–538](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L523-L538)

**职责：** 生成可复制采集摘要。
**结果：** 按顺序加入设备、Wh/mAh、可选共享提示、平均/峰值、电压/电流、时长、换档、采样、结束原因并以换行拼接。
**状态 / 副作用：** 分配行数组与字符串。
**边界：** 共享提示仅在 containsSharedChannel 时加入。
