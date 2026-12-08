<a id="sym-deviceentityview-portcardbounds-reduce-value-nextvalue-method-sig1"></a>
# `PortCardBounds.reduce(value:nextValue:)`

**签名：** `static func reduce(value: inout [Int: Anchor<CGRect>], nextValue: () -> [Int: Anchor<CGRect>])`<br>
**源码：** [DeviceEntityView.swift:285–287](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L285-L287)

**职责：** 合并多个子视图提供的端口锚点。

**流程：** 调用 nextValue；merge 并在键重复时选新值。
**状态 / 副作用：** 修改 value。
**边界：** 相同端口键采用 nextValue 值。

## 闭包
[简单闭包锚点](reduce-value-nextvalue/closures.md)

## 相关实现
- 被调者：[PortCardBounds.reduce(value:nextValue:).closure@value-merge-nextvalue-uniquingkeyswith](reduce-value-nextvalue/closures.md#sym-deviceentityview-portcardbounds-reduce-value-nextvalue-closure-value-merge-nextvalue-uniquingkeyswith-closure-sig1)
