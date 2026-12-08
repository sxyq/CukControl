<a id="sym-powerhistory-powerhistory-snapshot-at-method-sig1"></a>
# `PowerHistory.snapshot(_:at:)`

**签名：** `public func snapshot(_ windowSeconds: Double, at now: Double? = nil) -> [PowerPoint]`<br>
**源码：** [PowerHistory.swift:138–147](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L138-L147)

**职责：** 返回指定时间窗内的历史点。
**结果：** 窗口至少 1 秒；二分找下界并复制后缀。
**状态 / 副作用：** 分配结果数组。
**边界：** 只覆盖 firstPoint 之后保留区。

## 相关实现
- 调用者：[PowerHistory.chartProjection(_:at:)](chartprojection-at.md#sym-powerhistory-powerhistory-chartprojection-at-method-sig1)

**需求：** [R-10](../../../../../../10-需求/产品需求索引.md)
