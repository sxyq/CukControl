<a id="sym-settingswindow-settingscontroller-detachdevice-method-sig1"></a>
# `SettingsController.detachDevice(_:)`

**签名：** `func detachDevice(_ id: String)`<br>
**源码：** [SettingsWindow.swift:484–486](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L484-L486)

**职责：** 设备 ID 与当前设置目标一致时清除当前会话关联。

**流程：** 源码 L484–L486 顺序：<code>func detachDevice(_ id: String) {；if model.deviceAddress == id { attach(nil) }</code>。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** if model.deviceAddress == id { attach(nil) }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 相关实现
- 被调者：[SettingsController.attach(_:)](attach.md#sym-settingswindow-settingscontroller-attach-method-sig1)
