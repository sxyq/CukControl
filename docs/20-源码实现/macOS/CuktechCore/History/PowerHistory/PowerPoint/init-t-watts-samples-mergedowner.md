<a id="sym-powerhistory-powerpoint-init-t-watts-samples-mergedowner-initializer-sig1"></a>
# `PowerPoint.init(t:watts:samples:mergedOwner:)`

**签名：** `public init(t: Double, watts: [Double], samples: [CaptureSample?] = [], mergedOwner: Int? = nil)`<br>
**源码：** [PowerHistory.swift:15–20](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L15-L20)

**职责：** 保存时间、四路瓦数和可选样本。
**结果：** 逐项赋值。
**状态 / 副作用：** 构造值。
**边界：** 时间单调秒；缺失用负瓦数/nil。
