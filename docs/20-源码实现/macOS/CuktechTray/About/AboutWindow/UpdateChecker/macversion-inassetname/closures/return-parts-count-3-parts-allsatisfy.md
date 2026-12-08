<a id="sym-aboutwindow-updatechecker-macversion-inassetname-closure-return-parts-count-3-parts-allsatisfy-closure-sig1"></a>
# `return parts count 3 parts allsatisfy`

**源码：** [AboutWindow.swift:107–107](../../../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L107-L107)
**行为：** 接受全数字版本段。输入参数：当前版本段。返回值与错误：布尔值，无错误。实现流程：要求 Int 可解析且每字符为数字。调用关系：Swift 标准 allSatisfy 回调；闭包内无外部调用。状态与副作用：无。并发及生命周期：同步。边界条件：空段判 false。算法及性能：O(段字符数)。需求及验证证据：R-14；未验证：本轮未执行测试或构建。捕获值：无；触发条件：遍历每段；输入输出：Substring→Bool；状态变化：无。
