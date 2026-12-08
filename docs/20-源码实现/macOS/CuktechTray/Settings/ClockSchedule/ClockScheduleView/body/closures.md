# `ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack` 的简单闭包

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-picker-selection-port-closure-sig1"></a>
### `picker selection port`

**源码：** [ClockSchedule.swift:219–222](../../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L219-L222)
**触发：** SwiftUI 构建 Picker 内容。<br>
**行为：** 呈现“全部口”和四个端口选项。
**捕获：** port 绑定。
**子闭包：** [foreach-1-4-id-self](closures.md#sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-picker-selection-port-closure-foreach-1-4-id-self-closure-sig1)

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-picker-selection-port-closure-foreach-1-4-id-self-closure-sig1"></a>
### `foreach 1 4 id self`

**源码：** [ClockSchedule.swift:221–221](../../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L221-L221)
**触发：** Picker 构建端口选项时每个整数调用。<br>
**行为：** 为 1...4 每个端口生成名称和 tag。
**捕获：** 无外层值。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-picker-selection-daily-closure-sig1"></a>
### `picker selection daily`

**源码：** [ClockSchedule.swift:223–226](../../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L223-L226)
**触发：** SwiftUI 构建 Picker 内容。<br>
**行为：** 构建单次/每天两个重复选项。
**捕获：** daily 绑定。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-button-schedu-closure-sig1"></a>
### `button schedu`

**源码：** [ClockSchedule.swift:231–231](../../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L231-L231)
**触发：** 用户点击按钮。<br>
**行为：** 把当前选择提交为新规则。
**捕获：** schedule、device、port、daily、time。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-foreach-schedule-rules-filter-closure-sig1"></a>
### `foreach schedule rules filter`

**源码：** [ClockSchedule.swift:233–233](../../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L233-L233)
**触发：** SwiftUI ForEach 求值数据集合时。<br>
**行为：** 仅保留属于当前 device 的 schedule 规则。
**捕获：** device。
