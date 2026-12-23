<a id="sym-powerhistory-powerhistory-cumulativeoutput-port-maximumgap-method-sig1"></a>
# `PowerHistory.cumulativeOutput(port:maximumGap:)`

**签名：** `public func cumulativeOutput(port: Int, maximumGap: Double? = nil) -> [CaptureOutputPoint]`<br>
**源码：** [PowerHistory.swift:275–285](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L275-L285)

**职责：** 生成某端口全保留区间累计点。
**结果：** portSamples 后调用 accumulating。
**状态 / 副作用：** 分配数组。
**边界：** 历史窗口有界。

## 相关实现
- 被调者：[PowerHistory.portSamples(_:includingPrevious:)](portsamples-includingprevious.md#sym-powerhistory-powerhistory-portsamples-includingprevious-method-sig1)
