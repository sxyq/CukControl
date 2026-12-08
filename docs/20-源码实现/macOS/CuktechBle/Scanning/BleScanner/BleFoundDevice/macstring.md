<a id="sym-blescanner-blefounddevice-macstring-getter-sig1"></a>
# `BleFoundDevice.macString`

**签名：** `public var macString: String { get }`<br>
**源码：** [BleScanner.swift:14–16](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L14-L16)

**职责：** 按 MAC 字节 map 为两位大写十六进制，以冒号连接；输出字符串。
**结果：** 返回String；不抛错。
**状态 / 副作用：** 读取mac，不写状态。
**边界：** 无长度校验；输入由构造方提供。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。

## 闭包
[简单闭包锚点](macstring/closures.md)

## 相关实现
- 被调者：[BleFoundDevice.macString.closure@mac-map](macstring/closures.md#sym-blescanner-blefounddevice-macstring-closure-mac-map-closure-sig1)
