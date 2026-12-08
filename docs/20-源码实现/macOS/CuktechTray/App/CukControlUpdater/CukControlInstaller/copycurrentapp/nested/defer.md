<a id="sym-cukcontrolupdater-cukcontrolinstaller-copycurrentapp-defer-nested-function-sig1"></a>
# `CukControlInstaller.copyCurrentApp().$defer`

**签名：** `defer`<br>
**源码：** [CukControlUpdater.swift:29–29](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L29-L29)

**职责：** 清理暂存应用包。
**结果：** 无返回值；try? 忽略删除错误。

**流程：** 调用 FileManager.default.removeItem(at: staged)。
**状态 / 副作用：** 尝试删除暂存路径，不写用户配置。
**边界：** 源等于目标会在 defer 注册前返回；移动/替换后 staged 已不存在时删除错误被忽略。
