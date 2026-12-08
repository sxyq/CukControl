# `CaptureResult.orderedArchiveGroups(_:by:)` 的简单闭包

<a id="sym-capture-captureresult-orderedarchivegroups-by-closure-var-ordered-groups-map-closure-sig1"></a>
### `var ordered groups map`

**源码：** [Capture.swift:363–363](../../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L363-L363)
**触发：** 父实现体执行相应 map、filter、sort、contains 或 first(where:) 时。<br>
**行为：** 把分组映射为 ID 与端口有序记录。
**捕获：** 父实现体传入的当前样本/记录/局部集合。
**子闭包：** [var-ordered-groups-map-id-0-key-records-0-value-sorted](closures.md#sym-capture-captureresult-orderedarchivegroups-by-closure-var-ordered-groups-map-closure-var-ordered-groups-map-id-0-key-records-0-value-sorted-closure-sig1)

<a id="sym-capture-captureresult-orderedarchivegroups-by-closure-var-ordered-groups-map-closure-var-ordered-groups-map-id-0-key-records-0-value-sorted-closure-sig1"></a>
### `var ordered groups map id 0 key records 0 value sorted`

**源码：** [Capture.swift:363–363](../../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L363-L363)
**触发：** 外层 groups.map 正在构造一组的 records 字段时，由 sorted(by:) 比较组内候选记录。<br>
**行为：** 比较组内两条 CaptureResult.portIndex，按端口序号升序排列当前归档组。
**捕获：** 无外部捕获；参数 `$0`、`$1` 均为当前组内的 CaptureResult。
