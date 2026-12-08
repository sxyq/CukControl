<a id="sym-capture-captureresult-defaultfilename-getter-sig1"></a>
# `CaptureResult.defaultFileName`

**签名：** `public var defaultFileName: String { get }`<br>
**源码：** [Capture.swift:490–500](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L490-L500)

**职责：** 生成默认 CSV 文件名。
**结果：** 选择端口名或 P+索引；替换非法字符；按当前时区格式化开始时间；拼 app 名和扩展名。
**状态 / 副作用：** 创建 DateFormatter 与字符串。
**边界：** 同秒同端口可重名；日期格式 yyyyMMdd-HHmmss。

```mermaid
flowchart TD
    N0["选择端口名或 P+索引"]
    N1["替换非法字符"]
    N2["按当前时区格式化开始时间"]
    N3["拼 app 名和扩展名"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```
