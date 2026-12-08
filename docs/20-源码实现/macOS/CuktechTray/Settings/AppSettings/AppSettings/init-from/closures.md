# `AppSettings.init(from:)` 的简单闭包

<a id="sym-appsettings-appsettings-init-from-closure-filter-closure-sig1"></a>
### `filter`

**源码：** [AppSettings.swift:109–110](../../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L109-L110)
**触发：** 每次成功解码 clockRules 后，对每条规则同步调用。<br>
**行为：** 清除未引用有效设备或端口越界的定时规则。
**捕获：** devices。
**子闭包：** [filter-rule-in-devices-contains-where](closures.md#sym-appsettings-appsettings-init-from-closure-filter-closure-filter-rule-in-devices-contains-where-closure-sig1)
**子闭包：** [rule-port-map](closures.md#sym-appsettings-appsettings-init-from-closure-filter-closure-rule-port-map-closure-sig1)

<a id="sym-appsettings-appsettings-init-from-closure-filter-closure-filter-rule-in-devices-contains-where-closure-sig1"></a>
### `filter rule in devices contains where`

**源码：** [AppSettings.swift:109–109](../../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L109-L109)
**触发：** 外层规则筛选时逐个 profile 查询。<br>
**行为：** 判断某条时钟规则引用的设备是否仍存在。
**捕获：** rule.device。

<a id="sym-appsettings-appsettings-init-from-closure-filter-closure-rule-port-map-closure-sig1"></a>
### `rule port map`

**源码：** [AppSettings.swift:110–110](../../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L110-L110)
**触发：** rule.port 非 nil 时由 Optional.map 同步调用。<br>
**行为：** 验证非 nil 的时钟规则端口处于 1...4。
**捕获：** 无外层值；只读取输入端口。
