<a id="sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-defer-nested-function-sig3"></a>
# `CukControlUpdater.stageAndLaunch(_:).$defer`

**签名：** `defer`<br>
**源码：** [CukControlUpdater.swift:74–74](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L74-L74)

**职责：** 移除已下载的临时 zip 文件。
**结果：** 无返回值；try? 忽略删除错误。

**流程：** 调用 manager.removeItem(at: zip)。
**状态 / 副作用：** 尝试删除 URLSession 下载文件。
**边界：** 下载抛错时未注册；此后 HTTP、摘要、解压或签名失败仍执行。
