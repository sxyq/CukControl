# `TrayController.updateTitle(force:)` 的简单闭包

<a id="sym-traycontroller-traycontroller-updatetitle-force-closure-let-all-settings-devices-compactmap-closure-sig1"></a>
### `let all settings devices compactmap`

**源码：** [TrayController.swift:143–143](../../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L143-L143)
**行为：** 按 profile id 查设备字典；丢弃缺失设备。

<a id="sym-traycontroller-traycontroller-updatetitle-force-closure-let-online-all-filter-closure-sig1"></a>
### `let online all filter`

**源码：** [TrayController.swift:144–144](../../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L144-L144)
**行为：** 只保留 connected 快照。

<a id="sym-traycontroller-traycontroller-updatetitle-force-closure-let-watts-online-reduce-0-0-closure-sig1"></a>
### `let watts online reduce 0 0`

**源码：** [TrayController.swift:145–145](../../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L145-L145)
**行为：** 把在线 totalWatts 求和。

<a id="sym-traycontroller-traycontroller-updatetitle-force-closure-let-lines-all-map-closure-sig1"></a>
### `let lines all map`

**源码：** [TrayController.swift:148–150](../../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L148-L150)
**行为：** 生成每台设备的 label 与连接/停用状态文本。

<a id="sym-traycontroller-traycontroller-updatetitle-force-closure-let-colorkey-color-map-closure-sig1"></a>
### `let colorkey color map`

**源码：** [TrayController.swift:183–185](../../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L183-L185)
**行为：** 将 NSColor 分量编码进内容键。
