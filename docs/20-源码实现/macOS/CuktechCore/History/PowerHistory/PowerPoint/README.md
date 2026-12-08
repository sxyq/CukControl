# `PowerPoint`

源码：[PowerHistory.swift:7–39](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L7-L39)

一拍采样：单调时钟上的秒数 + 四路瓦数。  某一路 < 0 表示这一拍画不出点（没连上 / 这一路没读数 / C3+A 合并时被并进去的那一路）。 曲线在那里要**断开**，而不是连一条直线过去 —— 连过去会让「拔了线」看着像「功率平滑下降」。

## 属性
- `t`
- `watts`
- `samples`
- `mergedOwner`

## 实现入口
- [init(t:watts:samples:mergedOwner:)](init-t-watts-samples-mergedowner.md#sym-powerhistory-powerpoint-init-t-watts-samples-mergedowner-initializer-sig1)
- [at(_:)](at.md#sym-powerhistory-powerpoint-at-method-sig1)
- [sample(at:)](sample-at.md#sym-powerhistory-powerpoint-sample-at-method-sig1)
- [voltage(at:)](voltage-at.md#sym-powerhistory-powerpoint-voltage-at-method-sig1)
- [current(at:)](current-at.md#sym-powerhistory-powerpoint-current-at-method-sig1)
- [hasMeasuredInterval(at:since:)](hasmeasuredinterval-at-since.md#sym-powerhistory-powerpoint-hasmeasuredinterval-at-since-method-sig1)
