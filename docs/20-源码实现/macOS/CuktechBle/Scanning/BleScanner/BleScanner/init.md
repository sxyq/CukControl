<a id="sym-blescanner-blescanner-init-initializer-sig1"></a>
# `BleScanner.init()`

**签名：** `public override init()`<br>
**源码：** [BleScanner.swift:48–52](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L48-L52)

**职责：** super.init 后创建 CBCentralManager(delegate:self, queue:queue, ShowPowerAlert=true)。
**结果：** 初始化Scanner；不抛错。
**状态 / 副作用：** 创建并持有CBCentralManager。
**边界：** 需要系统提供CoreBluetooth及后续蓝牙授权。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
