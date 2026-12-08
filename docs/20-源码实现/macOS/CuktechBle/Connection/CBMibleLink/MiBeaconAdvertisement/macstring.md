<a id="sym-cbmiblelink-mibeaconadvertisement-macstring-getter-sig1"></a>
# `MiBeaconAdvertisement.macString`

**签名：** `public var macString: String { get }`<br>
**源码：** [CBMibleLink.swift:14–16](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L14-L16)

**职责：** 遍历 MAC 字节，转成 %02X 后冒号连接。
**结果：** 返回String；不抛错。
**状态 / 副作用：** 无共享状态读写。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
[简单闭包锚点](macstring/closures.md)

## 相关实现
- 被调者：[MiBeaconAdvertisement.macString.closure@mac-map](macstring/closures.md#sym-cbmiblelink-mibeaconadvertisement-macstring-closure-mac-map-closure-sig1)
