<a id="sym-deviceentityview-deviceentityview-classic-getter-sig1"></a>
# `DeviceEntityView.classic`

**签名：** `private var classic: Bool { get }`<br>
**源码：** [DeviceEntityView.swift:19–19](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L19-L19)

**职责：** 确定是否按用户设置显示经典平面设备图。
**结果：** Bool；设置开启且非预览/强调时 true。

**流程：** 三条件布尔表达式。
**状态 / 副作用：** 只读状态。
**边界：** 预览或模式强调优先使用三维视图。
