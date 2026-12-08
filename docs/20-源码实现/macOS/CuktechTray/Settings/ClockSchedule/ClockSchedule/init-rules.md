<a id="sym-clockschedule-clockschedule-init-rules-initializer-sig1"></a>
# `ClockSchedule.init(rules:)`

**签名：** `init(rules: [ClockRule])`<br>
**源码：** [ClockSchedule.swift:43–43](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L43-L43)

**职责：** 用持久化规则初始化 ObservableObject 调度状态。
**结果：** 初始化 ClockSchedule；不抛错。

**流程：** 将 rules 保存到实例状态；error、running、timer、attempts、awake 使用声明默认值。
**状态 / 副作用：** 保存规则数组；不启动 Timer，需 resume()。
**边界：** 不在此处重算 next 或校验规则。
