<a id="sym-traycontroller-traycontroller-snapshot-getter-sig1"></a>
# `TrayController.snapshot`

**签名：** `private var snapshot: DeviceSnapshot { get }`<br>
**源码：** [TrayController.swift:18–18](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L18-L18)

**职责：** 提供当前活动设备快照。输入参数：无。返回值与错误：active snapshot 或新空快照；无错误。实现流程：读取 activeDevice.snapshot。调用关系：TrayController 内部读者；读取 Devices.TrayController.activeDevice。状态与副作用：无。并发及生命周期：同步。边界条件：无活动设备时返回空值模型。算法及性能：O(1)。需求及验证证据：R-05；无 Tray 测试；未验证：本轮未执行测试或构建。
**结果：** Void (implicit)
