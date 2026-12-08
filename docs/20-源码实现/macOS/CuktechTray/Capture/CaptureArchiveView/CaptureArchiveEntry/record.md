<a id="sym-capturearchiveview-capturearchiveentry-record-getter-sig1"></a>
# `CaptureArchiveEntry.record`

**签名：** `var record: CaptureResult { get }`<br>
**源码：** [CaptureArchiveView.swift:6–6](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#L6-L6)

**职责：** 返回 records[0]。id、title、timeRange、periodText、energyText 和视图分支读取此代表项。
**结果：** Void (implicit)
**状态 / 副作用：** 同步只读，O(1)，无写入或异步任务。
**并发：** 同步只读，O(1)，无写入或异步任务。
