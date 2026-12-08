<a id="sym-models-devicesnapshot-rowdetail-method-sig1"></a>
# `DeviceSnapshot.rowDetail(_:)`

**签名：** `public func rowDetail(_ slot: PortSlot) -> String`<br>
**源码：** [Models.swift:186–192](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L186-L192)

**职责：** 生成端口左侧状态文字。
**结果：** 断电/无应答/passenger/空载文字，或格式化 V·A。；CSV 返回语义：String

**流程：** 按 enabled、hasData、passenger、idle 顺序判断后格式化。
**状态 / 副作用：** 分配文本。
**边界：** 状态优先次序决定显示；V 一位、A 两位。

## 相关实现
- 被调者：[DeviceSnapshot.isMergedPassenger(_:)](ismergedpassenger.md#sym-models-devicesnapshot-ismergedpassenger-method-sig1)
