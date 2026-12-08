# `DashboardView.body` 的简单闭包

<a id="sym-dashboardview-dashboardview-body-closure-navigationsplitview-closure-sig1"></a>
### `navigationsplitview`

**源码：** [DashboardView.swift:46–49](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L46-L49)
**行为：** 父实现体为 DashboardView.body；语法位置为 NavigationSplitView 左侧构建器；创建导航侧栏。

<a id="sym-dashboardview-dashboardview-body-closure-toolbar-closure-sig1"></a>
### `toolbar`

**源码：** [DashboardView.swift:72–72](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L72-L72)
**行为：** 父实现体为 DashboardView.body；提供 DashboardToolbar 内容。

<a id="sym-dashboardview-dashboardview-body-closure-onreceive-model-captures-closure-withanimation-archiveanimation-closure-sig1"></a>
### `withanimation archiveanimation`

**源码：** [DashboardView.swift:97–97](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L97-L97)
**行为：** 在删除分组时以 archiveAnimation 更新 archiveCaptures。

<a id="sym-dashboardview-dashboardview-body-closure-onreceive-model-capturereportorder-closure-sig1"></a>
### `onreceive model capturereportorder`

**源码：** [DashboardView.swift:106–106](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L106-L106)
**触发：** Publisher 发出事件时。<br>
**行为：** 父实现体为 DashboardView.body；接收模型报告顺序变化。

<a id="sym-dashboardview-dashboardview-body-closure-get-closure-sig1"></a>
### `get`

**源码：** [DashboardView.swift:120–120](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L120-L120)
**行为：** 父实现体为 DashboardView.body；由 pendingDeletion 是否存在决定 alert 展示。

<a id="sym-dashboardview-dashboardview-body-closure-presenting-pendingdeletion-closure-sig1"></a>
### `presenting pendingdeletion`

**源码：** [DashboardView.swift:122–125](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L122-L125)
**行为：** 构造删除确认的取消与删除操作。
**子闭包：** [button-role-cancel](closures.md#sym-dashboardview-dashboardview-body-closure-presenting-pendingdeletion-closure-button-role-cancel-closure-sig1)
**子闭包：** [button-role-destructive-model](closures.md#sym-dashboardview-dashboardview-body-closure-presenting-pendingdeletion-closure-button-role-destructive-model-closure-sig1)

<a id="sym-dashboardview-dashboardview-body-closure-presenting-pendingdeletion-closure-button-role-cancel-closure-sig1"></a>
### `button role cancel`

**源码：** [DashboardView.swift:123–123](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L123-L123)
**行为：** 取消删除确认。

<a id="sym-dashboardview-dashboardview-body-closure-presenting-pendingdeletion-closure-button-role-destructive-model-closure-sig1"></a>
### `button role destructive model`

**源码：** [DashboardView.swift:124–124](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L124-L124)
**行为：** 确认后删除该归档组所有端口记录。

<a id="sym-dashboardview-dashboardview-body-closure-message-closure-sig1"></a>
### `message`

**源码：** [DashboardView.swift:125–127](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L125-L127)
**行为：** 显示待删设备、时间范围和端口名单。

<a id="sym-dashboardview-dashboardview-body-closure-onchange-of-archiveportfilter-closure-sig1"></a>
### `onchange of archiveportfilter`

**源码：** [DashboardView.swift:128–128](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L128-L128)
**触发：** 绑定值变化时。<br>
**行为：** 端口过滤变化后保持当前归档选择可见。

<a id="sym-dashboardview-dashboardview-body-closure-onchange-of-onlycurrentdevice-closure-sig1"></a>
### `onchange of onlycurrentdevice`

**源码：** [DashboardView.swift:129–129](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L129-L129)
**触发：** 绑定值变化时。<br>
**行为：** 设备过滤变化后保持当前归档选择可见。
