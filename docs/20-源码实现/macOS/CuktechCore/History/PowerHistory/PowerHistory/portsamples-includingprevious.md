<a id="sym-powerhistory-powerhistory-portsamples-includingprevious-method-sig1"></a>
# `PowerHistory.portSamples(_:includingPrevious:)`

**签名：** `private func portSamples(_ port: Int, includingPrevious: Bool = false) -> [CaptureSample]`<br>
**源码：** [PowerHistory.swift:603–606](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L603-L606)

**职责：** 按零基端口下标返回可见事件，越界返回空数组。`includingPrevious` 仅为积分额外保留边界前的样本，供 [chartOutput](chartoutput-port-windowstart-maximumgap.md) 计算跨边界的有效部分。
