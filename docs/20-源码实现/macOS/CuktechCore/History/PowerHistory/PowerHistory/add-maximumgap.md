<a id="sym-powerhistory-powerhistory-add-maximumgap-method-sig1"></a>
# `PowerHistory.add(_:maximumGap:)`

**签名：** `public mutating func add(_ snap: DeviceSnapshot, maximumGap: Double = .infinity)`<br>
**源码：** [PowerHistory.swift:99–101](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L99-L101)

**职责：** 以当前 uptime 秒和给定 gap 添加快照。

**流程：** 转调 add(_:at:maximumGap:) 并传 Self.now。
**状态 / 副作用：** mutating 更新历史。
**边界：** 当前时间来自单调时钟。

## 相关实现
- 被调者：[PowerHistory.add(_:at:maximumGap:)](add-at-maximumgap.md#sym-powerhistory-powerhistory-add-at-maximumgap-method-sig1)

**需求：** [R-05](../../../../../../10-需求/产品需求索引.md)
