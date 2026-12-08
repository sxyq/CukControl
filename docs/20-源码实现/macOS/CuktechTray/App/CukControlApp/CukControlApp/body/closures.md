# `CukControlApp.body.closure@commands` 的简单闭包

<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-newitem-closure-sig1"></a>
### `commandgroup replacing newitem`

**源码：** [CukControlApp.swift:128–131](../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L128-L131)
**行为：** 替换新建项目菜单组。输入参数：无。返回值与错误：Void。实现流程：声明 dashboard 按钮与快捷键。调用关系：SwiftUI CommandGroup；含 dashboard action。状态与副作用：菜单配置。并发及生命周期：Scene 构建期。边界条件：无。算法及性能：O(1)。需求及验证证据：R-01；未验证：本轮未执行测试或构建。
**子闭包：** [button-delegate-l](closures.md#sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-newitem-closure-button-delegate-l-closure-sig1)

<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-newitem-closure-button-delegate-l-closure-sig1"></a>
### `button delegate l`

**源码：** [CukControlApp.swift:129–129](../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L129-L129)
**行为：** 恢复监测窗口。输入参数：无。返回值与错误：Void。实现流程：optional 调用 onShowDashboard。调用关系：Button；调用 PanelModel.onShowDashboard。状态与副作用：显示窗口。并发及生命周期：主线程动作。边界条件：controller nil 时无动作。算法及性能：O(1)。需求及验证证据：R-01；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-appsettings-closure-sig1"></a>
### `commandgroup replacing appsettings`

**源码：** [CukControlApp.swift:132–135](../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L132-L135)
**行为：** 替换 App Settings 菜单组。输入参数：无。返回值与错误：Void。实现流程：声明设置按钮与快捷键。调用关系：SwiftUI CommandGroup；含 settings action。状态与副作用：菜单配置。并发及生命周期：Scene 构建期。边界条件：无。算法及性能：O(1)。需求及验证证据：R-01/R-08；未验证：本轮未执行测试或构建。
**子闭包：** [button-delegate](closures.md#sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-appsettings-closure-button-delegate-closure-sig1)

<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-appsettings-closure-button-delegate-closure-sig1"></a>
### `button delegate`

**源码：** [CukControlApp.swift:133–133](../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L133-L133)
**行为：** 显示设备设置。输入参数：无。返回值与错误：Void。实现流程：optional 调用 PanelModel.onShowSettings。
