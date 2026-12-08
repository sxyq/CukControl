# `PowerHistory.add(_:at:maximumGap:)` 的简单闭包

<a id="sym-powerhistory-powerhistory-add-at-maximumgap-closure-let-connectionboundary-snap-connected-points-last-watts-allsatisfy-closure-sig1"></a>
### `let connectionboundary snap connected points last watts allsatisfy`

**源码：** [PowerHistory.swift:110–110](../../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L110-L110)
**行为：** 识别上一点是否四路均无数据。

<a id="sym-powerhistory-powerhistory-add-at-maximumgap-closure-let-samples-capturesample-0-4-map-closure-let-slot-snap-ports-first-where-closure-sig1"></a>
### `let slot snap ports first where`

**源码：** [PowerHistory.swift:114–114](../../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L114-L114)
**行为：** 在 ports 中找 index+1 的槽位。
**捕获：** snapshot、t、maximumGap 与 lastReadAt。

<a id="sym-powerhistory-powerhistory-add-at-maximumgap-closure-points-append-powerpoint-t-t-watts-samples-map-closure-sig1"></a>
### `points append powerpoint t t watts samples map`

**源码：** [PowerHistory.swift:124–124](../../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L124-L124)
**行为：** 提取每口瓦数或缺测 -1。
