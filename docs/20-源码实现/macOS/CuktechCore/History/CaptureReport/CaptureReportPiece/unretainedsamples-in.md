<a id="sym-capturereport-capturereportpiece-unretainedsamples-in-method-sig1"></a>
# `CaptureReportPiece.unretainedSamples(in:)`

**签名：** `private func unretainedSamples(in requested: ClosedRange<Date>) -> Double`<br>
**源码：** [CaptureReport.swift:91–97](../../../../../../../src/macos/Sources/CuktechCore/History/CaptureReport.swift#L91-L97)

**职责：** 估算采样上限造成的未保留样本秒数。
**结果：** 非负秒数；不抛错。；CSV 返回语义：Double

**流程：** 完整样本返回 0；否则取最后保留点绝对时间，与 piece/requested 求交，再求时长。
**边界：** 无样本时 omittedFrom 为 record.startedAt；结果下限 0。

## 闭包
[简单闭包锚点](unretainedsamples-in/closures.md)

## 相关实现
- 调用者：[CaptureReportPiece.totals(in:)](totals-in.md#sym-capturereport-capturereportpiece-totals-in-method-sig1)
- 被调者：[CaptureReportPiece.unretainedSamples(in:).closure@let-omittedfrom-record-stats-samples-last-map](unretainedsamples-in/closures.md#sym-capturereport-capturereportpiece-unretainedsamples-in-closure-let-omittedfrom-record-stats-samples-last-map-closure-sig1)
