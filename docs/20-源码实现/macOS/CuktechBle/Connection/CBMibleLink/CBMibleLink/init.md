<a id="sym-cbmiblelink-cbmiblelink-init-initializer-sig1"></a>
# `CBMibleLink.init()`

**签名：** `public override init()`<br>
**源码：** [CBMibleLink.swift:133–136](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L133-L136)

**职责：** 创建 delegate=self、串行 BLE queue、显示蓝牙提示的 CBCentralManager。
**结果：** 初始化对象；不抛错。
**状态 / 副作用：** 写入/清理字段：central。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
