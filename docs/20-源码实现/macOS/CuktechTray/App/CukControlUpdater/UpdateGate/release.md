<a id="sym-cukcontrolupdater-updategate-release-method-sig1"></a>
# `UpdateGate.release()`

**签名：** `func release()`<br>
**源码：** [CukControlUpdater.swift:18–18](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L18-L18)

**职责：** 释放更新占用。

**流程：** active=false。
**状态 / 副作用：** 清除 actor 占用。
**边界：** 仅失败路径调用。
**并发：** actor 隔离；成功流程由旧 App 退出。
