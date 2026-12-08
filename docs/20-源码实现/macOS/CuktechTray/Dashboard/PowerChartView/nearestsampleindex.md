<a id="sym-powerchartview-nearestsampleindex-function-sig1"></a>
# `nearestSampleIndex`

**签名：** `func nearestSampleIndex<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool = true) -> Int?`<br>
**源码：** [PowerChartView.swift:12–25](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L12-L25)

**职责：** 在有序或无序采样序列中找时间最近的样本下标。
**结果：** Int?；空数组返回 nil；相同距离时保留较小下标；不抛错。
**状态 / 副作用：** 同步调用 at；不改变 samples。
**边界：** 目标落在首尾之外时取边界样本；排序正确性由 isOrdered 参数调用方负责。

```mermaid
flowchart TD
    N0["空数组立即 nil"]
    N1["无序时以 indices.min 全扫距离"]
    N2["有序时 lower-bound 二分，再比较边界相邻两个样本"]
    N3["源码定位 L12–L25：<code>func nearestSampleIndex<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: B"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [return-samples-indices-min](nearestsampleindex/closures/return-samples-indices-min.md#sym-powerchartview-nearestsampleindex-closure-return-samples-indices-min-closure-sig1)

## 相关实现
- 被调者：[nearestSampleIndex.closure@return-samples-indices-min](nearestsampleindex/closures/return-samples-indices-min.md#sym-powerchartview-nearestsampleindex-closure-return-samples-indices-min-closure-sig1)
