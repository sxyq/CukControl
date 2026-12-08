<a id="sym-cukcontrolupdater-cukcontrolupdater-applystagedupdate-defer-nested-function-sig1"></a>
# `CukControlUpdater.applyStagedUpdate(_:).$defer`

**签名：** `defer`<br>
**源码：** [CukControlUpdater.swift:120–120](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L120-L120)

**职责：** 清理 staged update 工作目录。
**结果：** 无返回值；try? 忽略删除错误。

**流程：** 调用 manager.removeItem(at: work)。
**状态 / 副作用：** 尝试删除工作目录及剩余内容。
**边界：** 路径参数校验失败时尚未注册；目录删除错误不替代父方法结果。
