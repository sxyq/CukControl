<a id="sym-aboutwindow-updatechecker-parts-closure-v-split-separator-map-closure-sig1"></a>
# `v split separator map`

**源码：** [AboutWindow.swift:122–122](../../../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L122-L122)
**行为：** 解析单个版本段。输入参数：Substring。返回值与错误：Int，失败段取 0。实现流程：取前导数字并转整数。调用关系：Swift 标准 map；无其他调用。状态与副作用：无。并发及生命周期：同步。边界条件：无数字时 0。算法及性能：O(段字符数)。需求及验证证据：R-14；未验证：本轮未执行测试或构建。捕获值：无；触发条件：每段；输入输出：Substring→Int；状态变化：无。
