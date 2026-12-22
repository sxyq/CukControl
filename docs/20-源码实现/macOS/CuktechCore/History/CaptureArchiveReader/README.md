# `CaptureArchiveReader.swift`

源码：`src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift`

`CaptureArchiveReader` 为无状态归档读取器。`CaptureArchiveStore` 在线程队列读取归档摘要和选中的完整样本组；旧式 `read(in:)` 保留作完整记录批量读取入口。测试目录未发现此读取器的专门用例；本轮未执行测试。

## 类型
- `CaptureArchiveSummary`：摘要数据结构，源码 [CaptureArchiveReader.swift:3–58](../../../../../../src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#L3-L58)。
- [CaptureArchiveReader](CaptureArchiveReader/README.md)

## 入口
- `readSummaries(in:)`：[源码](../../../../../../src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#L61-L77)。
- `readGroup(_:in:)`：[源码](../../../../../../src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#L79-L92)。
- [read(in:)](CaptureArchiveReader/read-in.md)
