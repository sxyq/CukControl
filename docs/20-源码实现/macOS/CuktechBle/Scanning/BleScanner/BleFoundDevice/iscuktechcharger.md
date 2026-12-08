<a id="sym-blescanner-blefounddevice-iscuktechcharger-getter-sig1"></a>
# `BleFoundDevice.isCuktechCharger`

**签名：** `public var isCuktechCharger: Bool { get }`<br>
**源码：** [BleScanner.swift:23–23](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L23-L23)

**职责：** 比较 productId 与 XiaomiClient.targetProductID；扫描不调用此 getter。
**结果：** 返回Bool；不抛错。
**状态 / 副作用：** 读取productId与产品常量，无状态写入。
**边界：** 只判断目标产品号0x660E；不据此过滤扫描。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
