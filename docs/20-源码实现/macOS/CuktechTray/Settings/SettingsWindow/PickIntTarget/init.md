<a id="sym-settingswindow-pickinttarget-init-initializer-sig1"></a>
# `PickIntTarget.init(_:)`

**签名：** `init(_ handler: @escaping (Int) -> Void)`<br>
**源码：** [SettingsWindow.swift:453–453](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L453-L453)

**职责：** 保存 NSMenuItem 选择整数后执行的 handler。
**结果：** 初始化所属类型；不抛错。

**流程：** 源码 L453–L453 顺序：<code>init(_ handler: @escaping (Int) -&gt; Void) { self.handler = handler }</code>。
**状态 / 副作用：** 源码可见写入/调用：init(_ handler: @escaping (Int) -&gt; Void) { self.handler = handler }
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。
