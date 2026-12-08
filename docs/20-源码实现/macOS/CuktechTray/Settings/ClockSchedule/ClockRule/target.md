<a id="sym-clockschedule-clockrule-target-getter-sig1"></a>
# `ClockRule.target`

**签名：** `var target: String { get }`<br>
**源码：** [ClockSchedule.swift:18–18](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L18-L18)

**职责：** 将可选端口映射为端口名或“全部口”。
**结果：** String；nil 映射“全部口”，否则调用 PortData.portName。

**流程：** 对 port 使用 Optional.map；nil 时取默认文案。
**边界：** 非 nil 端口范围由规则创建及载入路径约束；getter 本身不校验。
