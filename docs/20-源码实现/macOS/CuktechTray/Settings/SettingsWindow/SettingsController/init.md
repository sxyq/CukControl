<a id="sym-settingswindow-settingscontroller-init-initializer-sig1"></a>
# `SettingsController.init()`

**签名：** `override init()`<br>
**源码：** [SettingsWindow.swift:472–475](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L472-L475)

**职责：** 建立设置控制器，并将模型 onAction 指向控制器 perform。
**结果：** 初始化所属类型；不抛错。
**状态 / 副作用：** 源码可见写入/调用：model.onAction = { [weak self] action in self?.perform(action) }
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L472–L475 顺序：<code>override init() {"]
    N1["super.init()"]
    N2["model.onAction = { [weak self] action in self?.perform(action) }</code>"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [model-onaction](init/closures/model-onaction.md#sym-settingswindow-settingscontroller-init-closure-model-onaction-closure-sig1)

## 相关实现
- 被调者：[SettingsController.init().closure@model-onaction](init/closures/model-onaction.md#sym-settingswindow-settingscontroller-init-closure-model-onaction-closure-sig1)
- 被调者：[SettingsController.perform(_:)](perform.md#sym-settingswindow-settingscontroller-perform-method-sig1)
