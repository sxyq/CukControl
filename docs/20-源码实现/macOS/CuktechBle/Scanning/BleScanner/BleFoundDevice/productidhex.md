<a id="sym-blescanner-blefounddevice-productidhex-getter-sig1"></a>
# `BleFoundDevice.productIdHex`

**签名：** `public var productIdHex: String { get }`<br>
**源码：** [BleScanner.swift:20–20](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L20-L20)

**职责：** 以 0x%04X 格式格式化 UInt16 产品号。
**结果：** 返回String；不抛错。
**状态 / 副作用：** 读取productId，无状态写入。
**边界：** 固定四位十六进制表示。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
