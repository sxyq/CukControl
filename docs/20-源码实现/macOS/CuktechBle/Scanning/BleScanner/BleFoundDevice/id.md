<a id="sym-blescanner-blefounddevice-id-getter-sig1"></a>
# `BleFoundDevice.id`

**签名：** `public var id: String { get }`<br>
**源码：** [BleScanner.swift:18–18](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L18-L18)

**职责：** 转发 macString，作为 Identifiable ID 和 devices 字典键。
**结果：** 返回String；不抛错。
**状态 / 副作用：** 读取macString，无状态写入。
**边界：** 标识由macString决定。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
