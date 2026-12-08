<a id="sym-capture-captureresult-csvtext-method-sig1"></a>
# `CaptureResult.csvText()`

**签名：** `public func csvText() -> String`<br>
**源码：** [Capture.swift:507–520](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L507-L520)

**职责：** 将 samples 编成固定格式 CSV 文本。
**结果：** 嵌套 num 用 POSIX locale；写表头；按顺序写相对秒、V、A、W、live；行尾 CRLF。
**状态 / 副作用：** 分配 String；不直接落盘。
**边界：** 精度固定 1/2/3/2 位；O(n) 输出大小。

```mermaid
flowchart TD
    N0["嵌套 num 用 POSIX locale"]
    N1["写表头"]
    N2["按顺序写相对秒、V、A、W、live"]
    N3["行尾 CRLF"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

**需求：** [R-11](../../../../../../10-需求/产品需求索引.md)

**测试：** [testCsvExport · CaptureTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/CaptureTests.swift)
