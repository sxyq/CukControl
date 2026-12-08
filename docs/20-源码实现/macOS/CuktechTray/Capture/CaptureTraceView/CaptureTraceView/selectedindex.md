<a id="sym-capturetraceview-capturetraceview-selectedindex-getter-sig1"></a>
# `CaptureTraceView.selectedIndex`

**签名：** `private var selectedIndex: Int? { get }`<br>
**源码：** [CaptureTraceView.swift:87–89](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L87-L89)

**职责：** 以悬停秒数定位最近样本
**结果：** 样本索引或 nil；无错误；无抛出

**流程：** selectedTime 非 nil 时调用 nearestSampleIndex
**状态 / 副作用：** 无
**边界：** 有序二分；乱序线性

## 闭包
[简单闭包锚点](selectedindex/closures.md)

## 相关实现
- 被调者：[CaptureTraceView.selectedIndex.closure@selectedtime-flatmap](selectedindex/closures.md#sym-capturetraceview-capturetraceview-selectedindex-closure-selectedtime-flatmap-closure-sig1)
