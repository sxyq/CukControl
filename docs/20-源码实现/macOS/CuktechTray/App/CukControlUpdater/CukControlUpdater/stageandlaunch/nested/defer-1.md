<a id="sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-defer-nested-function-sig1"></a>
# `CukControlUpdater.stageAndLaunch(_:).$defer`

**签名：** `defer`<br>
**源码：** [CukControlUpdater.swift:64–64](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L64-L64)

**职责：** 未交接 helper 时清理更新工作目录。
**结果：** 无返回值；try? 忽略删除错误。

**流程：** 仅当 handedOff 为 false 时删除 work。
**状态 / 副作用：** 交接前异常/返回时尝试删除目录；helper 启动成功后保留给 helper 使用。
**边界：** helper.run() 成功后标志置 true；此前异常路径才清理。
