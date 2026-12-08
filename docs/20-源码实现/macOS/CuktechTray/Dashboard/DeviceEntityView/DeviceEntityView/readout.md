<a id="sym-deviceentityview-deviceentityview-readout-method-sig1"></a>
# `DeviceEntityView.readout(_:)`

**签名：** `private func readout(_ port: PortSlot) -> String`<br>
**源码：** [DeviceEntityView.swift:176–182](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L176-L182)

**职责：** 为端口卡选择状态文案或功率读数。
**结果：** String；无错误。

**流程：** 依次判 disconnected、merged passenger、disabled、no data；否则调用 rowWattsText。
**边界：** 状态判断顺序决定优先展示文案。

## 相关实现
- 调用者：[DeviceEntityView.body](body.md#sym-deviceentityview-deviceentityview-body-getter-sig1)

**需求：** [R-16](../../../../../../10-需求/产品需求索引.md)
