<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-sig1"></a>
# `commands`

**源码：** [CukControlApp.swift:122–136](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L122-L136)
**行为：** 定义替换的三个菜单命令组。输入参数：无。返回值与错误：Void。实现流程：组装 appInfo/newItem/appSettings。调用关系：SwiftUI CommandMenu builder；内部再建 3 个 group 闭包。状态与副作用：注册命令。并发及生命周期：Scene 构建期。边界条件：回调检查 controller。算法及性能：固定 3 组。需求及验证证据：R-01；未验证：本轮未执行测试或构建。
**子闭包：** [commandgroup-replacing-appinfo](commands-commandgroup-replacing-a-1.md#sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-appinfo-closure-sig1)
**子闭包：** [commandgroup-replacing-newitem](../closures.md#sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-newitem-closure-sig1)
**子闭包：** [commandgroup-replacing-appsettings](../closures.md#sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-appsettings-closure-sig1)
