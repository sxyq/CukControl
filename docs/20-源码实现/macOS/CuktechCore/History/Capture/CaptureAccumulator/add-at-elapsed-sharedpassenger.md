<a id="sym-capture-captureaccumulator-add-at-elapsed-sharedpassenger-method-sig1"></a>
# `CaptureAccumulator.add(_:at:elapsed:sharedPassenger:)`

**签名：** `public mutating func add(_ d: PortData, at t: Date, elapsed: Double? = nil, sharedPassenger: Bool = false)`<br>
**源码：** [Capture.swift:274–315](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L274-L315)

**职责：** 更新单口累计状态并积分上一采样段。
**状态 / 副作用：** mutating 统计、samples、prev。
**边界：** 空载也计数；达到 cap 后只停存样本，统计继续；gap 超 1.5 秒不积分。

```mermaid
flowchart TD
    N0["算 power/active"]
    N1["更新计数、最新值和共享标记"]
    N2["建立样本时间"]
    N3["样本数未到 7200 时保存原始点"]
    N4["带载更新峰值/电压范围/活动时间"]
    N5["前点积分有效时加 Wh/V·s/A·s/有效秒并判换档"]
    N6["保存 prev"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```
