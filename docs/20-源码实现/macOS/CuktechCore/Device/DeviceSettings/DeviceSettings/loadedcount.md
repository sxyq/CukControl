<a id="sym-devicesettings-devicesettings-loadedcount-getter-sig1"></a>
# `DeviceSettings.loadedCount`

**签名：** `public var loadedCount: Int { get }`<br>
**源码：** [DeviceSettings.swift:176–186](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L176-L186)

**职责：** 统计已从设备读取的设置项数量。
**结果：** 返回六个非 nil 标量加非 nil 倒计时数；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 逐项累加；以 filter 数组项。
**状态 / 副作用：** 创建 filter 临时数组。
**边界：** false 也算已读取；negotiations 与 at 不计数。

## 闭包
- [n-countdowns-filter](loadedcount/closures/n-countdowns-filter.md#sym-devicesettings-devicesettings-loadedcount-closure-n-countdowns-filter-closure-sig1)

## 相关实现
- 被调者：[DeviceSettings.loadedCount.closure@n-countdowns-filter](loadedcount/closures/n-countdowns-filter.md#sym-devicesettings-devicesettings-loadedcount-closure-n-countdowns-filter-closure-sig1)
