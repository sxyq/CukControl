<a id="sym-aboutwindow-aboutview-showsstatus-getter-sig1"></a>
# `AboutView.showsStatus`

**签名：** `private var showsStatus: Bool { get }`<br>
**源码：** [AboutWindow.swift:177–180](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L177-L180)

**职责：** idle 时收起状态行。
**结果：** model.state 是否 idle；不抛错。

**流程：** 模式匹配，idle 返回 false，其余 true。
**状态 / 副作用：** 只读。
**边界：** 覆盖 State 全部 case。
