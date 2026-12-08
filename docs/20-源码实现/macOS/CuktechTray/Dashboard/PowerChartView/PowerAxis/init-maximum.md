<a id="sym-powerchartview-poweraxis-init-maximum-initializer-sig1"></a>
# `PowerAxis.init(maximum:)`

**签名：** `init(maximum: Double)`<br>
**源码：** [PowerChartView.swift:30–36](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L30-L36)

**职责：** 依据最大读数建立非负纵轴上限及易读刻度。
**结果：** 初始化 PowerAxis.upper 与 ticks；不抛错。
**状态 / 副作用：** 只初始化值类型字段并新建 ticks 数组。
**边界：** maximum 小于零时仍使用至少 0.1 的刻度区间；固定步长集合保证 first 有候选。

```mermaid
flowchart TD
    N0["以 12% 余量计算 raw/3"]
    N1["按 10 的数量级从 1、2、2.5、5、10 选刻度步长"]
    N2["ceil 得上限"]
    N3["stride 生成刻度"]
    N4["源码定位 L30–L36：<code>init(maximum: Double) { ⟶ let raw = max(0.1, maximum * 1.12) / 3</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
[简单闭包锚点](init-maximum/closures.md)

## 相关实现
- 被调者：[PowerAxis.init(maximum:).closure@let-step-1-0-2-2-5-5-10-first](init-maximum/closures.md#sym-powerchartview-poweraxis-init-maximum-closure-let-step-1-0-2-2-5-5-10-first-closure-sig1)
- 被调者：[PowerAxis.init(maximum:).closure@ticks-stride-from-0-0-through-upper-step-0-01-by-step-map](init-maximum/closures.md#sym-powerchartview-poweraxis-init-maximum-closure-ticks-stride-from-0-0-through-upper-step-0-01-by-step-map-closure-sig1)

**需求：** [R-10](../../../../../../10-需求/产品需求索引.md)
