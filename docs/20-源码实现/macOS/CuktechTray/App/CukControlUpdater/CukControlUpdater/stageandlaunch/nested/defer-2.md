<a id="sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-defer-nested-function-sig2"></a>
# `CukControlUpdater.stageAndLaunch(_:).$defer`

**签名：** `defer`<br>
**源码：** [CukControlUpdater.swift:70–70](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L70-L70)

**职责：** 结束下载请求会话。
**结果：** 无返回值；invalidateAndCancel() 不抛错。

**流程：** 调用 URLSession.invalidateAndCancel()。
**状态 / 副作用：** 取消未完成任务并使会话失效。
**边界：** URLSession 创建后才注册；仅覆盖其后的请求路径。
