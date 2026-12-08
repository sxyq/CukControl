<a id="sym-models-devicesnapshot-rowname-method-sig1"></a>
# `DeviceSnapshot.rowName(_:)`

**签名：** `public func rowName(_ slot: PortSlot) -> String`<br>
**源码：** [Models.swift:180–183](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L180-L183)

**职责：** 返回端口行名称，合并 owner 显示 C3+A。
**结果：** 组合 owner 返回 mergedPairName，否则 slot.name。；CSV 返回语义：String

**流程：** 判断合并/owner 后选名。
**边界：** 只改变合并 owner 的显示名。
