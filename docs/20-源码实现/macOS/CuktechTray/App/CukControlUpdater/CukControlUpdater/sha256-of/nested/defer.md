<a id="sym-cukcontrolupdater-cukcontrolupdater-sha256-of-defer-nested-function-sig1"></a>
# `CukControlUpdater.sha256(of:).$defer`

**签名：** `defer`<br>
**源码：** [CukControlUpdater.swift:164–164](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L164-L164)

**职责：** 关闭摘要读取文件句柄。
**结果：** 无返回值；try? 忽略关闭错误。

**流程：** 调用 file.close()。
**状态 / 副作用：** 释放当前文件句柄。
**边界：** FileHandle 初始化失败时未注册；关闭错误不替代读取/摘要错误。
