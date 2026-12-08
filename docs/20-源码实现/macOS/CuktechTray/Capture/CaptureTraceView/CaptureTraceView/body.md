<a id="sym-capturetraceview-capturetraceview-body-getter-sig1"></a>
# `CaptureTraceView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [CaptureTraceView.swift:98–273](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L98-L273)

**职责：** 展示单口曲线、选区统计、缺测提示与最近读数
**结果：** View；无错误；无抛出

**流程：** 覆盖状态/指标切换→Chart 分段标记→hover tooltip→双轴→范围文字和读数
**状态 / 副作用：** hover/范围/指标写入 @ViewState
**边界：** 只用保留样本；间隔>1.5秒灰带；负值断点不绘制；空载样本零值保留

## 闭包
[简单闭包锚点](body/closures.md)
- [vstack-alignment-leading-spacing-18](body/closures/vstack-alignment-leading-spacing-18.md#sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-sig1)

## 相关实现
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
- 被调者：[CaptureTraceView.body.closure@onchange-of-selectedrange](body/closures.md#sym-capturetraceview-capturetraceview-body-closure-onchange-of-selectedrange-closure-sig1)
- 被调者：[CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18](body/closures/vstack-alignment-leading-spacing-18.md#sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-sig1)
- 被调者：[CaptureTraceView.init(accumulator:port:)](init-accumulator-port.md#sym-capturetraceview-capturetraceview-init-accumulator-port-initializer-sig1)
- 被调者：[CaptureTraceView.value(at:)](value-at.md#sym-capturetraceview-capturetraceview-value-at-method-sig1)

```mermaid
flowchart LR
    N0["PortData.portName(_:)"]
    THIS --> N0
    N1["CaptureTraceView.init(accumulator:port:)"]
    THIS --> N1
    N2["CaptureTraceView.value(at:)"]
    THIS --> N2
    THIS["CaptureTraceView.body"]
```
