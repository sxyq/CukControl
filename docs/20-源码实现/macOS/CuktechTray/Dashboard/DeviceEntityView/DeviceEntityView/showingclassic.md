<a id="sym-deviceentityview-deviceentityview-showingclassic-getter-sig1"></a>
# `DeviceEntityView.showingClassic`

**签名：** `private var showingClassic: Bool { get }`<br>
**源码：** [DeviceEntityView.swift:20–20](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L20-L20)

**职责：** 统一经典模式和三维场景不可用时的平面回退条件。
**结果：** Bool，classic 或 sceneUnavailable。

**流程：** 逻辑 OR。
**状态 / 副作用：** 只读。
**边界：** 场景不可用总回退经典图，不改变用户设置。
