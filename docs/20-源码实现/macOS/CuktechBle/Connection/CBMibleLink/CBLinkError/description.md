<a id="sym-cbmiblelink-cblinkerror-description-getter-sig1"></a>
# `CBLinkError.description`

**签名：** `public var description: String { get }`<br>
**源码：** [CBMibleLink.swift:47–56](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L47-L56)

**职责：** 按 CBLinkError case 返回中文错误文本。
**结果：** 返回String；不抛错。
**状态 / 副作用：** 无共享状态读写。
**边界：** 源码分支：case .bluetoothUnavailable(let s): return "蓝牙不可用：\(s)"；case .deviceNotFound(let s): return "没扫到设备：\(s)"；case .timeout(let s): return "超时：\(s)"。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
