<a id="sym-capturereport-capturereportpiece-totals-in-method-sig1"></a>
# `CaptureReportPiece.totals(in:)`

**签名：** `func totals(in requested: ClosedRange<Date>) -> CaptureReportTotals?`<br>
**源码：** [CaptureReport.swift:99–124](../../../../../../../src/macos/Sources/CuktechCore/History/CaptureReport.swift#L99-L124)

**职责：** 计算片段在请求窗口中的能量、电量和样本汇总。
**结果：** 不相交 nil；相交返回 totals。；CSV 返回语义：CaptureReportTotals?
**状态 / 副作用：** 读取 record，无变更。
**边界：** lower>upper 返回 nil；完整记录快捷路径要求整段覆盖。

```mermaid
flowchart TD
    N0["裁切区间"]
    N1["整条记录全覆盖则复用 accumulator 总计"]
    N2["否则转相对秒、调用 statistics 重算，并加入未保留秒"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 被调者：[CaptureReportPiece.unretainedSamples(in:)](unretainedsamples-in.md#sym-capturereport-capturereportpiece-unretainedsamples-in-method-sig1)

**需求：** [R-11](../../../../../../10-需求/产品需求索引.md)
