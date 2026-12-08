<a id="sym-capture-capturesample-integral-to-in-maximumgap-method-sig1"></a>
# `CaptureSample.integral(to:in:maximumGap:)`

**签名：** `public func integral(to next: CaptureSample, in range: ClosedRange<Double>? = nil, maximumGap: Double) -> (seconds: Double, wh: Double, vs: Double, amps: Double)?`<br>
**源码：** [Capture.swift:48–64](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L48-L64)

**职责：** 计算相邻样本在选定区间的实测积分。
**结果：** 拒绝乘客、无效/超长间隔、负功率与共享状态切换；截取范围；空载终点只计秒；同档电压线性插值，跨档保持前值。
**状态 / 副作用：** 不改样本。
**边界：** dt 秒；Wh 除 3600；同档阈值 0.35V；无效区间 nil。

```mermaid
flowchart TD
    N0["拒绝乘客、无效/超长间隔、负功率与共享状态切换"]
    N1["截取范围"]
    N2["空载终点只计秒"]
    N3["同档电压线性插值，跨档保持前值"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```
