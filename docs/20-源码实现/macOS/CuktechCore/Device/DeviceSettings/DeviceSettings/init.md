<a id="sym-devicesettings-devicesettings-init-initializer-sig1"></a>
# `DeviceSettings.init()`

**签名：** `public init()`<br>
**源码：** [DeviceSettings.swift:173–173](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L173-L173)

**职责：** 建立未读取设置模型。
**结果：** 可选字段 nil；倒计时/协商数组四项，at distantPast。；CSV 返回语义：Void (implicit)

**流程：** 使用属性默认值。
**状态 / 副作用：** 初始化值。
**边界：** 未知设置维持 nil，不当作关闭。

## 相关实现
- 调用者：[DeviceSettings.screenTimeoutCase](screentimeoutcase.md#sym-devicesettings-devicesettings-screentimeoutcase-getter-sig1)
