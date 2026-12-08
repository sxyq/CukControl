<a id="sym-cukcontrolupdater-cukcontrolupdater-sha256-of-closure-return-hash-finalize-map-closure-sig1"></a>
# `return hash finalize map`

**源码：** [CukControlUpdater.swift:167–167](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L167-L167)
**行为：** 编码摘要字节。输入参数：一个 digest byte。返回值与错误：两字符 String。实现流程：String(format: "%02x", byte)。调用关系：map 回调；被调 Foundation String(format:).状态与副作用：无。并发及生命周期：同步。边界条件：UInt8 固定范围。算法及性能：常量时间/字节。需求及验证证据：R-14；未验证：本轮未执行测试或构建。
