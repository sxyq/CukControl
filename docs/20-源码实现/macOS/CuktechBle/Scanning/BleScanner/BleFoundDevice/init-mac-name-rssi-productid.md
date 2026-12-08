<a id="sym-blescanner-blefounddevice-init-mac-name-rssi-productid-initializer-sig1"></a>
# `BleFoundDevice.init(mac:name:rssi:productId:)`

**签名：** `public init(mac: [UInt8], name: String, rssi: Int, productId: UInt16)`<br>
**源码：** [BleScanner.swift:25–30](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L25-L30)

**职责：** 按源码顺序赋值 mac、name、rssi、productId。
**结果：** 初始化值类型；不抛错。
**状态 / 副作用：** 初始化mac/name/rssi/productId四个值字段。
**边界：** 初始化器不验证MAC长度或字段范围。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
