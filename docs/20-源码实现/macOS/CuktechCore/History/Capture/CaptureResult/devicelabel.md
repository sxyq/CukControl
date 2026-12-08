<a id="sym-capture-captureresult-devicelabel-getter-sig1"></a>
# `CaptureResult.deviceLabel`

**签名：** `public var deviceLabel: String { get }`<br>
**源码：** [Capture.swift:402–406](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L402-L406)

**职责：** 组合设备名称与地址展示。
**结果：** 无地址用旧记录提示；有非空名称拼接名称/地址；否则返回地址。
**状态 / 副作用：** 字符串构造。
**边界：** 兼容缺地址/名称。

```mermaid
flowchart TD
    N0["无地址用旧记录提示"]
    N1["有非空名称拼接名称/地址"]
    N2["否则返回地址"]
    N0 --> N1
    N1 --> N2
```
