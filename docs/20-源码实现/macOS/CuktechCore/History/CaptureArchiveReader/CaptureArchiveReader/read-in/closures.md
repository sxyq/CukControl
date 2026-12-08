# `CaptureArchiveReader.read(in:)` 的简单闭包

<a id="sym-capturearchivereader-capturearchivereader-read-in-closure-filter-closure-sig1"></a>
### `filter`

**源码：** [CaptureArchiveReader.swift:6–6](../../../../../../../../src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#L6-L6)
**触发：** contentsOfDirectory 返回条目后。<br>
**行为：** 筛选 .json 与 .json.gz 文件。

<a id="sym-capturearchivereader-capturearchivereader-read-in-closure-sorted-closure-sig1"></a>
### `sorted`

**源码：** [CaptureArchiveReader.swift:7–7](../../../../../../../../src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#L7-L7)
**触发：** 筛选后排序。<br>
**行为：** 让 gzip 项排在普通 JSON 前。

<a id="sym-capturearchivereader-capturearchivereader-read-in-closure-batch-allsatisfy-closure-sig1"></a>
### `batch allsatisfy`

**源码：** [CaptureArchiveReader.swift:27–28](../../../../../../../../src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#L27-L28)
**触发：** 数组解码并通过数量/端口初筛后。<br>
**行为：** 验证批量结果来自同一采集和设备。
**捕获：** first。
