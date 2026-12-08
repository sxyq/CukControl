<a id="sym-capturearchivereader-capturearchivereader-read-in-method-sig1"></a>
# `CaptureArchiveReader.read(in:)`

**签名：** `public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)`<br>
**源码：** [CaptureArchiveReader.swift:4–44](../../../../../../../src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#L4-L44)

**职责：** 读取 JSON 与 gzip 批量采集记录，按 id 去重并报告不可读文件数。
**结果：** records 按 startedAt 降序；unreadable 为逐文件失败数；目录枚举错误整体抛出。；CSV 返回语义：(records: [CaptureResult], unreadable: Int)
**状态 / 副作用：** 读取目录/文件；gzip 分支启动 /usr/bin/gzip 并读取 stdout；不改归档。
**边界：** 无效单文件计 unreadable 后继续；目录读取失败向上传播。
**并发：** 同步阻塞函数，无 Actor；gzip 子进程由当前线程等待。

```mermaid
flowchart TD
    N0["列目录"]
    N1["筛 JSON/JSON.GZ 并排序"]
    N2["逐文件读取或运行 gzip"]
    N3["先尝试四记录批量解码并验证端口/时间/设备一致，再退到单条解码"]
    N4["校验端口和起止时间"]
    N5["按 id 汇总"]
    N6["捕获单文件错误并累加 unreadable"]
    N7["最终排序"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
```

## 闭包
[简单闭包锚点](read-in/closures.md)
- [guard-records-allsatisfy](read-in/closures/guard-records-allsatisfy.md#sym-capturearchivereader-capturearchivereader-read-in-closure-guard-records-allsatisfy-closure-sig1)
- [return-results-values-sorted](read-in/closures/return-results-values-sorted.md#sym-capturearchivereader-capturearchivereader-read-in-closure-return-results-values-sorted-closure-sig1)

## 相关实现
- 调用者：[PanelModel.loadCaptures()](../../../../CuktechTray/Dashboard/PanelView/PanelModel/loadcaptures.md#sym-panelview-panelmodel-loadcaptures-method-sig1)
- 调用者：[PanelModel.loadCaptures().closure@capturesqueue-async](../../../../CuktechTray/Dashboard/PanelView/PanelModel/loadcaptures/closures/capturesqueue-async.md#sym-panelview-panelmodel-loadcaptures-closure-capturesqueue-async-closure-sig1)
- 被调者：[CaptureArchiveReader.read(in:).closure@batch-allsatisfy](read-in/closures.md#sym-capturearchivereader-capturearchivereader-read-in-closure-batch-allsatisfy-closure-sig1)
- 被调者：[CaptureArchiveReader.read(in:).closure@filter](read-in/closures.md#sym-capturearchivereader-capturearchivereader-read-in-closure-filter-closure-sig1)
- 被调者：[CaptureArchiveReader.read(in:).closure@guard-records-allsatisfy](read-in/closures/guard-records-allsatisfy.md#sym-capturearchivereader-capturearchivereader-read-in-closure-guard-records-allsatisfy-closure-sig1)
- 被调者：[CaptureArchiveReader.read(in:).closure@return-results-values-sorted](read-in/closures/return-results-values-sorted.md#sym-capturearchivereader-capturearchivereader-read-in-closure-return-results-values-sorted-closure-sig1)
- 被调者：[CaptureArchiveReader.read(in:).closure@sorted](read-in/closures.md#sym-capturearchivereader-capturearchivereader-read-in-closure-sorted-closure-sig1)

**需求：** [R-11](../../../../../../10-需求/产品需求索引.md)
