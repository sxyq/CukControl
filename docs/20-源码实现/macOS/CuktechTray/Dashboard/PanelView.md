# PanelView.swift 实现说明

源码：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift
源码版本：5ce95d67116dd8ab943c62da124c6caaa9387a89。面板状态/命令桥接、紧凑弹出面板和独立 Dashboard 的共享布局均在此文件。

## 普通实现体

<a id="sym-panelview-panelmodel-capturestats-willset-sig1"></a>
### <code>PanelModel.captureStats</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.captureStats#willSet#var captureStats: CaptureAccumulator? { willSet }
完整签名：var captureStats: CaptureAccumulator? { willSet }；起止行：20–20；访问级别：internal；所属类型：PanelModel。
功能与设计目的：采集统计变化且有可见窗口时通知 ObservableObject 刷新。
输入参数：willSet 的 newValue；不读取。
返回值与错误：Void。
实现流程：PanelModel.isPresenting 为 true 时 objectWillChange.send。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：可发送对象变更事件；不保存 newValue 外的数据。
并发及生命周期：由属性写入线程执行；调用方负责主线程 UI 写入。
边界条件：无可呈现窗口时不主动发送此项通知。
算法及性能：O(w)，检查 NSApp.windows。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-button-closure-sig1"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button#closure#closure()#callsite#Button
完整签名：closure()；起止行：524–524；访问级别：private；所属类型/上下文：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button 执行；源码位置 L524–L524：<code>Button { model.togglePin() } label: { Image(systemName: model.pinned ? "pin.fill" : "pin") }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.togglePin、model.pinned。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button；源码定位 L524–L524。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.togglePin、model.pinned。。

<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-button-model-togglepin-label-closure-sig1"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-togglepin-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-togglepin-label#closure#closure()#callsite#Button { model.togglePin() } label:
完整签名：closure()；起止行：524–524；访问级别：private；所属类型/上下文：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-togglepin-label 执行；源码位置 L524–L524：<code>Button { model.togglePin() } label: { Image(systemName: model.pinned ? "pin.fill" : "pin") }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button label builder；构建控件时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-togglepin-label；源码定位 L524–L524。
触发条件：SwiftUI Button label builder；构建控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-button-closure-sig2"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button#closure#closure()#callsite#Button#occurrence#2
完整签名：closure()；起止行：527–527；访问级别：private；所属类型/上下文：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button 执行；源码位置 L527–L527：<code>Button { model.onShowSettings?() } label: { Image(systemName: "gearshape") }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onShowSettings。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button；源码定位 L527–L527。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onShowSettings。。

<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-button-model-onshowsettings-label-closure-sig1"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-onshowsettings-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-onshowsettings-label#closure#closure()#callsite#Button { model.onShowSettings?() } label:
完整签名：closure()；起止行：527–527；访问级别：private；所属类型/上下文：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-onshowsettings-label 执行；源码位置 L527–L527：<code>Button { model.onShowSettings?() } label: { Image(systemName: "gearshape") }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button label builder；构建控件时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-onshowsettings-label；源码定位 L527–L527。
触发条件：SwiftUI Button label builder；构建控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-button-closure-sig3"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button#closure#closure()#callsite#Button#occurrence#3
完整签名：closure()；起止行：529–529；访问级别：private；所属类型/上下文：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button 执行；源码位置 L529–L529：<code>Button { model.onShowDashboard?() } label: { Image(systemName: "arrow.up.left.and.arrow.down.right") }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onShowDashboard。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button；源码定位 L529–L529。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onShowDashboard。。

<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-button-model-onshowdashboard-label-closure-sig1"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-onshowdashboard-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-onshowdashboard-label#closure#closure()#callsite#Button { model.onShowDashboard?() } label:
完整签名：closure()；起止行：529–529；访问级别：private；所属类型/上下文：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-onshowdashboard-label 执行；源码位置 L529–L529：<code>Button { model.onShowDashboard?() } label: { Image(systemName: "arrow.up.left.and.arrow.down.right") }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button label builder；构建控件时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-onshowdashboard-label；源码定位 L529–L529。
触发条件：SwiftUI Button label builder；构建控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelcontroller-init-closure-model-onpinchanged-closure-sig1"></a>
### <code>PanelController.init().closure@model-onpinchanged</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.init().closure@model-onpinchanged#closure#closure(pinned)#callsite#model.onPinChanged =
完整签名：closure(pinned)；起止行：545–547；访问级别：internal；所属类型/上下文：PanelController.init()。
功能与设计目的：把 pin 状态变化传给 PanelController，切换 NSPopover 行为。
输入参数：索引参数：pinned；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelController.init().closure@model-onpinchanged 执行；源码位置 L545–L547：<code>model.onPinChanged = { [weak self] pinned in ⟶ self?.popover?.behavior = pinned ? .applicationDefined : .transient ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.init()#initializer#override init()</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：闭包动态调用者未从当前源码调用点确认。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onPinChanged。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelController.init()；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.init()#initializer#override init()。
语法位置：PanelController.init().closure@model-onpinchanged；源码定位 L545–L547。
触发条件：闭包动态调用者未从当前源码调用点确认；属于源码调用语义，未作为运行结果验证。
捕获值：self（显式 capture list）。
输入、输出与状态变化：输入 pinned；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onPinChanged。。
<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-sig1"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)
完整签名：closure()；起止行：514–531；访问级别：private；所属类型/上下文：PanelView.compactActions.closure@glasseffectcontainer-spacing-8。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8 执行；源码位置 L514–L531：<code>HStack(spacing: 8) { ⟶ Menu { ⟶ … ⟶ .help("打开独立监测窗口").accessibilityLabel("打开独立监测窗口") ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8#closure#closure()#callsite#GlassEffectContainer(spacing: 8)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button#closure#closure()#callsite#Button</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button#closure#closure()#callsite#Button#occurrence#2</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button#closure#closure()#callsite#Button#occurrence#3</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-onshowdashboard-label#closure#closure()#callsite#Button { model.onShowDashboard?() } label:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-onshowsettings-label#closure#closure()#callsite#Button { model.onShowSettings?() } label:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@button-model-togglepin-label#closure#closure()#callsite#Button { model.togglePin() } label:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu#closure#closure()#callsite#Menu</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8#closure#closure()#callsite#GlassEffectContainer(spacing: 8)。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8；源码定位 L514–L531。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-menu-closure-sig1"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu#closure#closure()#callsite#Menu
完整签名：closure()；起止行：515–521；访问级别：private；所属类型/上下文：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu 执行；源码位置 L515–L521：<code>Menu { ⟶ Picker("读取间隔", selection: Binding(get: { model.pollInterval }, set: { model.setPollInterval($0) })) { ⟶ … ⟶ Button("关于 \(BuildInfo.appName)") { model.onShowAbout?() } ⟶ } label: { Label("每 \(Int(model.pollInterval)) 秒", systemImage: "clock") }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@button-buildinfo-appname-mo#closure#closure()#callsite#Button("关于 \(BuildInfo.appName)") { mo</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@label#closure#closure()#callsite#} label:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0#closure#closure()#callsite#Picker("读取间隔", selection: Binding(get: { model.pollInterval }, set: { model.setPollInterval($0) })) {</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu；源码定位 L515–L521。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-menu-closure-picker-selection-binding-get-model-closure-sig1"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model#closure#closure()#callsite#Picker("读取间隔", selection: Binding(get: { model.
完整签名：closure()；起止行：516–516；访问级别：internal；所属类型/上下文：PanelView。
功能与设计目的：为 Picker/Toggle 读取当前模型值，并在控件写值时调用对应设置方法。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model 执行；源码位置 L516–L516：<code>Picker("读取间隔", selection: Binding(get: { model.pollInterval }, set: { model.setPollInterval($0) })) {</code>。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Binding getter/setter；控件读取值或提交新值时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.pollInterval、model.setPollInterval。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu#closure#closure()#callsite#Menu</code>。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model；源码定位 L516–L516。
触发条件：SwiftUI Binding getter/setter；控件读取值或提交新值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.pollInterval、model.setPollInterval。。

<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-menu-closure-picker-selection-binding-get-model-pollinterval-set-model-closure-sig1"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model#closure#closure($0)#callsite#Picker("读取间隔", selection: Binding(get: { model.pollInterval }, set: { model.
完整签名：closure($0)；起止行：516–516；访问级别：internal；所属类型/上下文：PanelView。
功能与设计目的：为 Picker/Toggle 读取当前模型值，并在控件写值时调用对应设置方法。
输入参数：索引参数：$0；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model 执行；源码位置 L516–L516：<code>Picker("读取间隔", selection: Binding(get: { model.pollInterval }, set: { model.setPollInterval($0) })) {</code>。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Binding getter/setter；控件读取值或提交新值时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.pollInterval、model.setPollInterval。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu#closure#closure()#callsite#Menu</code>。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model；源码定位 L516–L516。
触发条件：SwiftUI Binding getter/setter；控件读取值或提交新值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 $0；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.pollInterval、model.setPollInterval。。

<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-menu-closure-picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0-closure-sig1"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0#closure#closure()#callsite#Picker("读取间隔", selection: Binding(get: { model.pollInterval }, set: { model.setPollInterval($0) })) {
完整签名：closure()；起止行：516–518；访问级别：private；所属类型/上下文：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu。
功能与设计目的：为 Picker/Toggle 读取当前模型值，并在控件写值时调用对应设置方法。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0 执行；源码位置 L516–L518：<code>Picker("读取间隔", selection: Binding(get: { model.pollInterval }, set: { model.setPollInterval($0) })) { ⟶ ForEach([1.0, 2, 3, 5, 10], id: \.self) { Text("每 \(Int($0)) 秒").tag($0) } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu#closure#closure()#callsite#Menu</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0.closure@foreach-1-0-2-3-5-10-id-self#closure#closure($0)#callsite#ForEach([1.0, 2, 3, 5, 10], id: \.self)</code>；框架动态调用：SwiftUI Binding getter/setter；控件读取值或提交新值时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.pollInterval、model.setPollInterval。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu#closure#closure()#callsite#Menu。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0；源码定位 L516–L518。
触发条件：SwiftUI Binding getter/setter；控件读取值或提交新值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.pollInterval、model.setPollInterval。。

<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-menu-closure-picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0-closure-foreach-1-0-2-3-5-10-id-self-closure-sig1"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0.closure@foreach-1-0-2-3-5-10-id-self</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0.closure@foreach-1-0-2-3-5-10-id-self#closure#closure($0)#callsite#ForEach([1.0, 2, 3, 5, 10], id: \.self)
完整签名：closure($0)；起止行：517–517；访问级别：private；所属类型/上下文：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：$0；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0.closure@foreach-1-0-2-3-5-10-id-self 执行；源码位置 L517–L517：<code>ForEach([1.0, 2, 3, 5, 10], id: \.self) { Text("每 \(Int($0)) 秒").tag($0) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0#closure#closure()#callsite#Picker("读取间隔", selection: Binding(get: { model.pollInterval }, set: { model.setPollInterval($0) })) {</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：每次调用 O(n)（n 为集合项/采样点数）；额外空间随返回集合或视图树增长，资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0#closure#closure()#callsite#Picker("读取间隔", selection: Binding(get: { model.pollInterval }, set: { model.setPollInterval($0) })) {。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@picker-selection-binding-get-model-pollinterval-set-model-setpollinterval-0.closure@foreach-1-0-2-3-5-10-id-self；源码定位 L517–L517。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 $0；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-menu-closure-button-buildinfo-appname-mo-closure-sig1"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@button-buildinfo-appname-mo</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@button-buildinfo-appname-mo#closure#closure()#callsite#Button("关于 \(BuildInfo.appName)") { mo
完整签名：closure()；起止行：520–520；访问级别：private；所属类型/上下文：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@button-buildinfo-appname-mo 执行；源码位置 L520–L520：<code>Button("关于 \(BuildInfo.appName)") { model.onShowAbout?() }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu#closure#closure()#callsite#Menu</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onShowAbout。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu#closure#closure()#callsite#Menu。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu.closure@button-buildinfo-appname-mo；源码定位 L520–L520。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onShowAbout。。

<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-hstack-spacing-8-closure-label-closure-sig1"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@label#closure#closure()#callsite#} label:
完整签名：closure()；起止行：521–521；访问级别：private；所属类型/上下文：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@label 执行；源码位置 L521–L521：<code>} label: { Label("每 \(Int(model.pollInterval)) 秒", systemImage: "clock") }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@menu#closure#closure()#callsite#Menu</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8.closure@label；源码定位 L521–L521。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。
<a id="sym-panelview-panelview-connectionbanner-compact-closure-hstack-spacing-12-closure-sig1"></a>
### <code>PanelView.connectionBanner(compact:).closure@hstack-spacing-12</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)
完整签名：closure()；起止行：473–489；访问级别：private；所属类型/上下文：PanelView.connectionBanner(compact:)。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.connectionBanner(compact:).closure@hstack-spacing-12 执行；源码位置 L473–L489：<code>HStack(spacing: 12) { ⟶ Image(systemName: "info.circle.fill").foregroundStyle(.orange) ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:)#method#private func connectionBanner(compact: Bool) -> some View</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-model#closure#closure()#callsite#Button("启用设备") { model.</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-paired#closure#closure()#callsite#Button(paired ? "重新连接" : "开始配对") {</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-paired#closure#closure()#callsite#Button(paired ? "重新连接" : "配对充电器") {</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if model.device?.profile.enabled == false {；} else if compact {
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.connectionBanner(compact:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:)#method#private func connectionBanner(compact: Bool) -> some View。
语法位置：PanelView.connectionBanner(compact:).closure@hstack-spacing-12；源码定位 L473–L489。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：message、compact。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-connectionbanner-compact-closure-hstack-spacing-12-closure-button-model-closure-sig1"></a>
### <code>PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-model</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-model#closure#closure()#callsite#Button("启用设备") { model.
完整签名：closure()；起止行：479–479；访问级别：private；所属类型/上下文：PanelView.connectionBanner(compact:).closure@hstack-spacing-12。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-model 执行；源码位置 L479–L479：<code>Button("启用设备") { model.onToggleDevice?() }.buttonStyle(.glass)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onToggleDevice。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.connectionBanner(compact:).closure@hstack-spacing-12；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)。
语法位置：PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-model；源码定位 L479–L479。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onToggleDevice。。

<a id="sym-panelview-panelview-connectionbanner-compact-closure-hstack-spacing-12-closure-button-paired-closure-sig1"></a>
### <code>PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-paired</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-paired#closure#closure()#callsite#Button(paired ? "重新连接" : "开始配对") {
完整签名：closure()；起止行：481–483；访问级别：private；所属类型/上下文：PanelView.connectionBanner(compact:).closure@hstack-spacing-12。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-paired 执行；源码位置 L481–L483：<code>Button(paired ? "重新连接" : "开始配对") { ⟶ if paired { model.reconnect() } else { model.onPair?() } ⟶ }.buttonStyle(.glassProminent).controlSize(.small)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.reconnect、model.onPair。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：if paired { model.reconnect() } else { model.onPair?() }
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.connectionBanner(compact:).closure@hstack-spacing-12；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)。
语法位置：PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-paired；源码定位 L481–L483。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.reconnect、model.onPair。。

<a id="sym-panelview-panelview-connectionbanner-compact-closure-hstack-spacing-12-closure-button-paired-closure-sig2"></a>
### <code>PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-paired</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-paired#closure#closure()#callsite#Button(paired ? "重新连接" : "配对充电器") {
完整签名：closure()；起止行：485–487；访问级别：private；所属类型/上下文：PanelView.connectionBanner(compact:).closure@hstack-spacing-12。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-paired 执行；源码位置 L485–L487：<code>Button(paired ? "重新连接" : "配对充电器") { ⟶ if paired { model.reconnect() } else { model.onPair?() } ⟶ }.buttonStyle(.borderedProminent)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.reconnect、model.onPair。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：if paired { model.reconnect() } else { model.onPair?() }
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.connectionBanner(compact:).closure@hstack-spacing-12；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)。
语法位置：PanelView.connectionBanner(compact:).closure@hstack-spacing-12.closure@button-paired；源码定位 L485–L487。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.reconnect、model.onPair。。

<a id="sym-panelview-panelview-connectionbanner-compact-closure-background-closure-sig1"></a>
### <code>PanelView.connectionBanner(compact:).closure@background</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@background#closure#closure()#callsite#.background
完整签名：closure()；起止行：491–493；访问级别：private；所属类型/上下文：PanelView.connectionBanner(compact:)。
功能与设计目的：执行父实现体调用点要求的闭包逻辑；源码片段列出调用语句。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.connectionBanner(compact:).closure@background 执行；源码位置 L491–L493：<code>.background { ⟶ if !compact { RoundedRectangle(cornerRadius: 14).fill(Theme.card) } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:)#method#private func connectionBanner(compact: Bool) -> some View</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：闭包动态调用者未从当前源码调用点确认。
状态与副作用：不直接写入视图或模型状态；效果为返回调用点要求的结果。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if !compact { RoundedRectangle(cornerRadius: 14).fill(Theme.card) }
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.connectionBanner(compact:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:)#method#private func connectionBanner(compact: Bool) -> some View。
语法位置：PanelView.connectionBanner(compact:).closure@background；源码定位 L491–L493。
触发条件：闭包动态调用者未从当前源码调用点确认；属于源码调用语义，未作为运行结果验证。
捕获值：compact。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：不直接写入视图或模型状态；效果为返回调用点要求的结果。。

<a id="sym-panelview-panelview-connectionbanner-compact-closure-overlay-closure-sig1"></a>
### <code>PanelView.connectionBanner(compact:).closure@overlay</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@overlay#closure#closure()#callsite#.overlay
完整签名：closure()；起止行：494–496；访问级别：private；所属类型/上下文：PanelView.connectionBanner(compact:)。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.connectionBanner(compact:).closure@overlay 执行；源码位置 L494–L496：<code>.overlay { ⟶ if !compact { RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1) } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:)#method#private func connectionBanner(compact: Bool) -> some View</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if !compact { RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1) }
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.connectionBanner(compact:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:)#method#private func connectionBanner(compact: Bool) -> some View。
语法位置：PanelView.connectionBanner(compact:).closure@overlay；源码定位 L494–L496。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：compact。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-capturebanner-compact-closure-hstack-spacing-12-closure-sig1"></a>
### <code>PanelView.captureBanner(compact:).closure@hstack-spacing-12</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.captureBanner(compact:).closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)
完整签名：closure()；起止行：502–505；访问级别：private；所属类型/上下文：PanelView.captureBanner(compact:)。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.captureBanner(compact:).closure@hstack-spacing-12 执行；源码位置 L502–L505：<code>HStack(spacing: 12) { ⟶ Label(capture, systemImage: "record.circle.fill").foregroundStyle(.red) ⟶ Spacer(minLength: 8) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.captureBanner(compact:)#method#private func captureBanner(compact: Bool) -> some View</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.captureBanner(compact:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.captureBanner(compact:)#method#private func captureBanner(compact: Bool) -> some View。
语法位置：PanelView.captureBanner(compact:).closure@hstack-spacing-12；源码定位 L502–L505。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：capture。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-sig1"></a>
### <code>PanelView.compactActions.closure@glasseffectcontainer-spacing-8</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8#closure#closure()#callsite#GlassEffectContainer(spacing: 8)
完整签名：closure()；起止行：513–533；访问级别：private；所属类型/上下文：PanelView.compactActions。
功能与设计目的：执行父实现体调用点要求的闭包逻辑；源码片段列出调用语句。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactActions.closure@glasseffectcontainer-spacing-8 执行；源码位置 L513–L533：<code>GlassEffectContainer(spacing: 8) { ⟶ HStack(spacing: 8) { ⟶ … ⟶ .buttonStyle(.glass).controlSize(.small) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions#getter#private var compactActions: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>；框架动态调用：闭包动态调用者未从当前源码调用点确认。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.pollInterval、model.setPollInterval、model.onShowAbout、model.togglePin、model.pinned、model.onShowSettings、model.onShowDashboard。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactActions；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions#getter#private var compactActions: some View { get }。
语法位置：PanelView.compactActions.closure@glasseffectcontainer-spacing-8；源码定位 L513–L533。
触发条件：闭包动态调用者未从当前源码调用点确认；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.pollInterval、model.setPollInterval、model.onShowAbout、model.togglePin、model.pinned、model.onShowSettings、model.onShowDashboard。。
<a id="sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-hstack-closure-picker-selection-binding-get-model-closure-sig1"></a>
### <code>PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model#closure#closure()#callsite#Picker("时间范围", selection: Binding(get: { model.
完整签名：closure()；起止行：428–428；访问级别：internal；所属类型/上下文：PanelView。
功能与设计目的：为 Picker/Toggle 读取当前模型值，并在控件写值时调用对应设置方法。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model 执行；源码位置 L428–L428：<code>Picker("时间范围", selection: Binding(get: { model.chartSeconds }, set: { model.setChartSeconds($0) })) {</code>。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Binding getter/setter；控件读取值或提交新值时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.chartSeconds、model.setChartSeconds。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack#closure#closure()#callsite#HStack</code>。
语法位置：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model；源码定位 L428–L428。
触发条件：SwiftUI Binding getter/setter；控件读取值或提交新值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.chartSeconds、model.setChartSeconds。。

<a id="sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-hstack-closure-picker-selection-binding-get-model-chartseconds-set-model-closure-sig1"></a>
### <code>PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model#closure#closure($0)#callsite#Picker("时间范围", selection: Binding(get: { model.chartSeconds }, set: { model.
完整签名：closure($0)；起止行：428–428；访问级别：internal；所属类型/上下文：PanelView。
功能与设计目的：为 Picker/Toggle 读取当前模型值，并在控件写值时调用对应设置方法。
输入参数：索引参数：$0；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model 执行；源码位置 L428–L428：<code>Picker("时间范围", selection: Binding(get: { model.chartSeconds }, set: { model.setChartSeconds($0) })) {</code>。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Binding getter/setter；控件读取值或提交新值时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.chartSeconds、model.setChartSeconds。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack#closure#closure()#callsite#HStack</code>。
语法位置：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model；源码定位 L428–L428。
触发条件：SwiftUI Binding getter/setter；控件读取值或提交新值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 $0；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.chartSeconds、model.setChartSeconds。。

<a id="sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-hstack-closure-picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0-closure-foreach-panelmodel-spanchoices-id-self-closure-sig1"></a>
### <code>PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0.closure@foreach-panelmodel-spanchoices-id-self</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0.closure@foreach-panelmodel-spanchoices-id-self#closure#closure($0)#callsite#ForEach(PanelModel.spanChoices, id: \.self)
完整签名：closure($0)；起止行：429–429；访问级别：private；所属类型/上下文：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：$0；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0.closure@foreach-panelmodel-spanchoices-id-self 执行；源码位置 L429–L429：<code>ForEach(PanelModel.spanChoices, id: \.self) { Text("最近 " + PanelModel.spanLabel($0)).tag($0) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0#closure#closure()#callsite#Picker("时间范围", selection: Binding(get: { model.chartSeconds }, set: { model.setChartSeconds($0) })) {</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.spanLabel(_:)#method#static func spanLabel(_ seconds: Int) -> String</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：每次调用 O(n)（n 为集合项/采样点数）；额外空间随返回集合或视图树增长，资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0#closure#closure()#callsite#Picker("时间范围", selection: Binding(get: { model.chartSeconds }, set: { model.setChartSeconds($0) })) {。
语法位置：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0.closure@foreach-panelmodel-spanchoices-id-self；源码定位 L429–L429。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 $0；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-powerchartview-model-model-compact-compact-focusedport-showallports-compact-nil-selectedport-closure-sig1"></a>
### <code>PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@powerchartview-model-model-compact-compact-focusedport-showallports-compact-nil-selectedport</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@powerchartview-model-model-compact-compact-focusedport-showallports-compact-nil-selectedport#closure#closure(port)#callsite#PowerChartView(model: model, compact: compact, focusedPort: showAllPorts || compact ? nil : selectedPort)
完整签名：closure(port)；起止行：433–435；访问级别：private；所属类型/上下文：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16。
功能与设计目的：构造 Charts 图元、坐标轴、悬停注释或实时采样标记。
输入参数：索引参数：port；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@powerchartview-model-model-compact-compact-focusedport-showallports-compact-nil-selectedport 执行；源码位置 L433–L435：<code>PowerChartView(model: model, compact: compact, focusedPort: showAllPorts || compact ? nil : selectedPort) { port in ⟶ if let port { selectedPort = port; showAllPorts = false } else { showAllPorts = true } ⟶ }.id(model.deviceAddress).frame(height: compact ? 90 : nil)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: compact ? 8 : 16)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if let port { selectedPort = port; showAllPorts = false } else { showAllPorts = true }
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: compact ? 8 : 16)。
语法位置：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@powerchartview-model-model-compact-compact-focusedport-showallports-compact-nil-selectedport；源码定位 L433–L435。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：compact。
输入、输出与状态变化：输入 port；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-modeentry-closure-button-closure-sig1"></a>
### <code>PanelView.modeEntry.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry.closure@button#closure#closure()#callsite#Button
完整签名：closure()；起止行：441–441；访问级别：internal；所属类型/上下文：PanelView。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.modeEntry.closure@button 执行；源码位置 L441–L441：<code>Button { changeScene(to: selectingMode ? .monitor : .mode) } label: {</code>。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.changeScene(to:)#method#private func changeScene(to next: DashboardPresentation)</code>；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：不直接写入视图或模型状态；效果为返回调用点要求的结果。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.modeEntry；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry#getter#private var modeEntry: some View { get }</code>。
语法位置：PanelView.modeEntry.closure@button；源码定位 L441–L441。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：不直接写入视图或模型状态；效果为返回调用点要求的结果。。

<a id="sym-panelview-panelview-modeentry-closure-button-changescene-to-selectingmode-monitor-mode-label-closure-sig1"></a>
### <code>PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label#closure#closure()#callsite#Button { changeScene(to: selectingMode ? .monitor : .mode) } label:
完整签名：closure()；起止行：441–455；访问级别：private；所属类型/上下文：PanelView.modeEntry。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label 执行；源码位置 L441–L455：<code>Button { changeScene(to: selectingMode ? .monitor : .mode) } label: { ⟶ HStack(spacing: 6) { ⟶ … ⟶ .contentShape(Rectangle()) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry#getter#private var modeEntry: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.name(_:)#method#public static func name(_ value: Int) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>；框架动态调用：SwiftUI Button label builder；构建控件时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：if selectingMode {；} else {
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.modeEntry；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry#getter#private var modeEntry: some View { get }。
语法位置：PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label；源码定位 L441–L455。
触发条件：SwiftUI Button label builder；构建控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-modeentry-closure-button-changescene-to-selectingmode-monitor-mode-label-closure-hstack-spacing-6-closure-sig1"></a>
### <code>PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label.closure@hstack-spacing-6</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)
完整签名：closure()；起止行：442–450；访问级别：private；所属类型/上下文：PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label.closure@hstack-spacing-6 执行；源码位置 L442–L450：<code>HStack(spacing: 6) { ⟶ if selectingMode { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label#closure#closure()#callsite#Button { changeScene(to: selectingMode ? .monitor : .mode) } label:</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.name(_:)#method#public static func name(_ value: Int) -> String</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if selectingMode {；} else {
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label#closure#closure()#callsite#Button { changeScene(to: selectingMode ? .monitor : .mode) } label:。
语法位置：PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label.closure@hstack-spacing-6；源码定位 L442–L450。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-changescene-to-closure-withanimation-reducemotion-nil-dashboardpresentation-animation-closure-sig1"></a>
### <code>PanelView.changeScene(to:).closure@withanimation-reducemotion-nil-dashboardpresentation-animation</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.changeScene(to:).closure@withanimation-reducemotion-nil-dashboardpresentation-animation#closure#closure()#callsite#withAnimation(reduceMotion ? nil : DashboardPresentation.animation)
完整签名：closure()；起止行：461–463；访问级别：private；所属类型/上下文：PanelView.changeScene(to:)。
功能与设计目的：为父实现体集合/序列操作生成元素映射、谓词或比较结果。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.changeScene(to:).closure@withanimation-reducemotion-nil-dashboardpresentation-animation 执行；源码位置 L461–L463：<code>withAnimation(reduceMotion ? nil : DashboardPresentation.animation) { ⟶ presentation = next ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.changeScene(to:)#method#private func changeScene(to next: DashboardPresentation)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI withAnimation 回调；父事件执行动画变更时执行。
状态与副作用：不直接写入视图或模型状态；效果为返回调用点要求的结果。
并发及生命周期：父方法当前线程同步调用；集合闭包按元素执行，调用点未标记并发。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：每次调用 O(n)（n 为集合项/采样点数）；额外空间随返回集合或视图树增长，资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.changeScene(to:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.changeScene(to:)#method#private func changeScene(to next: DashboardPresentation)。
语法位置：PanelView.changeScene(to:).closure@withanimation-reducemotion-nil-dashboardpresentation-animation；源码定位 L461–L463。
触发条件：SwiftUI withAnimation 回调；父事件执行动画变更时执行；属于源码调用语义，未作为运行结果验证。
捕获值：next。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：不直接写入视图或模型状态；效果为返回调用点要求的结果。。
<a id="sym-panelview-panelview-sceneaction-closure-button-closure-sig1"></a>
### <code>PanelView.sceneAction.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction.closure@button#closure#closure()#callsite#Button
完整签名：closure()；起止行：375–377；访问级别：private；所属类型/上下文：PanelView.sceneAction。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.sceneAction.closure@button 执行；源码位置 L375–L377：<code>Button { ⟶ changeScene(to: selectingPreview ? .monitor : .preview) ⟶ } label: {</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction#getter#private var sceneAction: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：不直接写入视图或模型状态；效果为返回调用点要求的结果。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.sceneAction；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction#getter#private var sceneAction: some View { get }。
语法位置：PanelView.sceneAction.closure@button；源码定位 L375–L377。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：不直接写入视图或模型状态；效果为返回调用点要求的结果。。

<a id="sym-panelview-panelview-sceneaction-closure-label-closure-sig1"></a>
### <code>PanelView.sceneAction.closure@label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction.closure@label#closure#closure()#callsite#} label:
完整签名：closure()；起止行：377–389；访问级别：private；所属类型/上下文：PanelView.sceneAction。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.sceneAction.closure@label 执行；源码位置 L377–L389：<code>} label: { ⟶ HStack(spacing: 4) { ⟶ … ⟶ .contentShape(Rectangle()) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction#getter#private var sceneAction: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction.closure@label.closure@hstack-spacing-4#closure#closure()#callsite#HStack(spacing: 4)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.sceneAction；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction#getter#private var sceneAction: some View { get }。
语法位置：PanelView.sceneAction.closure@label；源码定位 L377–L389。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-sceneaction-closure-label-closure-hstack-spacing-4-closure-sig1"></a>
### <code>PanelView.sceneAction.closure@label.closure@hstack-spacing-4</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction.closure@label.closure@hstack-spacing-4#closure#closure()#callsite#HStack(spacing: 4)
完整签名：closure()；起止行：378–382；访问级别：private；所属类型/上下文：PanelView.sceneAction.closure@label。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.sceneAction.closure@label.closure@hstack-spacing-4 执行；源码位置 L378–L382：<code>HStack(spacing: 4) { ⟶ Image(systemName: selectingPreview ? "chevron.left" : "arrow.up.left.and.arrow.down.right") ⟶ .frame(width: 14) ⟶ Text(selectingPreview ? "返回监测" : "展开预览") ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction.closure@label#closure#closure()#callsite#} label:</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.sceneAction.closure@label；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction.closure@label#closure#closure()#callsite#} label:。
语法位置：PanelView.sceneAction.closure@label.closure@hstack-spacing-4；源码定位 L378–L382。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-entitysection-closure-return-vstack-spacing-5-closure-sig1"></a>
### <code>PanelView.entitySection.closure@return-vstack-spacing-5</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.entitySection.closure@return-vstack-spacing-5#closure#closure()#callsite#return VStack(spacing: 5)
完整签名：closure()；起止行：400–411；访问级别：private；所属类型/上下文：PanelView.entitySection。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.entitySection.closure@return-vstack-spacing-5 执行；源码位置 L400–L411：<code>return VStack(spacing: 5) { ⟶ layout { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.entitySection#getter#private var entitySection: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.entitySection.closure@return-vstack-spacing-5.closure@layout#closure#closure()#callsite#layout</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if !selectingMode && !selectingPreview {
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.entitySection；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.entitySection#getter#private var entitySection: some View { get }。
语法位置：PanelView.entitySection.closure@return-vstack-spacing-5；源码定位 L400–L411。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：horizontal、layout。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-entitysection-closure-return-vstack-spacing-5-closure-layout-closure-sig1"></a>
### <code>PanelView.entitySection.closure@return-vstack-spacing-5.closure@layout</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.entitySection.closure@return-vstack-spacing-5.closure@layout#closure#closure()#callsite#layout
完整签名：closure()；起止行：401–410；访问级别：private；所属类型/上下文：PanelView.entitySection.closure@return-vstack-spacing-5。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.entitySection.closure@return-vstack-spacing-5.closure@layout 执行；源码位置 L401–L410：<code>layout { ⟶ DeviceEntityView(snapshot: snap, selectedPort: $selectedPort, modeEmphasis: selectingMode, ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.entitySection.closure@return-vstack-spacing-5#closure#closure()#callsite#return VStack(spacing: 5)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if !selectingMode && !selectingPreview {
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.entitySection.closure@return-vstack-spacing-5；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.entitySection.closure@return-vstack-spacing-5#closure#closure()#callsite#return VStack(spacing: 5)。
语法位置：PanelView.entitySection.closure@return-vstack-spacing-5.closure@layout；源码定位 L401–L410。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：horizontal、layout。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-sig1"></a>
### <code>PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: compact ? 8 : 16)
完整签名：closure()；起止行：424–436；访问级别：private；所属类型/上下文：PanelView.chartSection(compact:)。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16 执行；源码位置 L424–L436：<code>VStack(alignment: .leading, spacing: compact ? 8 : 16) { ⟶ HStack { ⟶ … ⟶ }.id(model.deviceAddress).frame(height: compact ? 90 : nil) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:)#method#private func chartSection(compact: Bool) -> some View</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.spanLabel(_:)#method#static func spanLabel(_ seconds: Int) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack#closure#closure()#callsite#HStack</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@powerchartview-model-model-compact-compact-focusedport-showallports-compact-nil-selectedport#closure#closure(port)#callsite#PowerChartView(model: model, compact: compact, focusedPort: showAllPorts || compact ? nil : selectedPort)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if let port { selectedPort = port; showAllPorts = false } else { showAllPorts = true }
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.chartSection(compact:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:)#method#private func chartSection(compact: Bool) -> some View。
语法位置：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16；源码定位 L424–L436。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：compact。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-hstack-closure-sig1"></a>
### <code>PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack#closure#closure()#callsite#HStack
完整签名：closure()；起止行：425–432；访问级别：private；所属类型/上下文：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack 执行；源码位置 L425–L432：<code>HStack { ⟶ Text("输出趋势").font(compact ? Theme.medium.weight(.medium) : Theme.large.weight(.semibold)) ⟶ … ⟶ .pickerStyle(.menu).labelsHidden().fixedSize().controlSize(.small) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: compact ? 8 : 16)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.spanLabel(_:)#method#static func spanLabel(_ seconds: Int) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0#closure#closure()#callsite#Picker("时间范围", selection: Binding(get: { model.chartSeconds }, set: { model.setChartSeconds($0) })) {</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: compact ? 8 : 16)。
语法位置：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack；源码定位 L425–L432。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：compact。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-hstack-closure-picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0-closure-sig1"></a>
### <code>PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0#closure#closure()#callsite#Picker("时间范围", selection: Binding(get: { model.chartSeconds }, set: { model.setChartSeconds($0) })) {
完整签名：closure()；起止行：428–430；访问级别：private；所属类型/上下文：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack。
功能与设计目的：为 Picker/Toggle 读取当前模型值，并在控件写值时调用对应设置方法。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0 执行；源码位置 L428–L430：<code>Picker("时间范围", selection: Binding(get: { model.chartSeconds }, set: { model.setChartSeconds($0) })) { ⟶ ForEach(PanelModel.spanChoices, id: \.self) { Text("最近 " + PanelModel.spanLabel($0)).tag($0) } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack#closure#closure()#callsite#HStack</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.spanLabel(_:)#method#static func spanLabel(_ seconds: Int) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0.closure@foreach-panelmodel-spanchoices-id-self#closure#closure($0)#callsite#ForEach(PanelModel.spanChoices, id: \.self)</code>；框架动态调用：SwiftUI Binding getter/setter；控件读取值或提交新值时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.chartSeconds、model.setChartSeconds。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack#closure#closure()#callsite#HStack。
语法位置：PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0；源码定位 L428–L430。
触发条件：SwiftUI Binding getter/setter；控件读取值或提交新值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.chartSeconds、model.setChartSeconds。。
<a id="sym-panelview-panelview-compactpanel-closure-vstack-alignment-leading-spacing-12-closure-vstack-spacing-0-closure-foreach-snap-ports-id-index-closure-portmonitorrow-model-model-port-port-expanded-expandedport-port-index-compact-true-closure-sig1"></a>
### <code>PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index.closure@portmonitorrow-model-model-port-port-expanded-expandedport-port-index-compact-true</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index.closure@portmonitorrow-model-model-port-port-expanded-expandedport-port-index-compact-true#closure#closure()#callsite#PortMonitorRow(model: model, port: port, expanded: expandedPort == port.index, compact: true)
完整签名：closure()；起止行：309–311；访问级别：private；所属类型/上下文：PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index。
功能与设计目的：执行父实现体调用点要求的闭包逻辑；源码片段列出调用语句。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index.closure@portmonitorrow-model-model-port-port-expanded-expandedport-port-index-compact-true 执行；源码位置 L309–L311：<code>PortMonitorRow(model: model, port: port, expanded: expandedPort == port.index, compact: true) { ⟶ expandedPort = expandedPort == port.index ? nil : port.index ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index#closure#closure(port)#callsite#ForEach(snap.ports, id: \.index)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：闭包动态调用者未从当前源码调用点确认。
状态与副作用：不直接写入视图或模型状态；效果为返回调用点要求的结果。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index#closure#closure(port)#callsite#ForEach(snap.ports, id: \.index)。
语法位置：PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index.closure@portmonitorrow-model-model-port-port-expanded-expandedport-port-index-compact-true；源码定位 L309–L311。
触发条件：闭包动态调用者未从当前源码调用点确认；属于源码调用语义，未作为运行结果验证。
捕获值：port。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：不直接写入视图或模型状态；效果为返回调用点要求的结果。。

<a id="sym-panelview-panelview-dashboardpanel-closure-vstack-alignment-leading-spacing-14-closure-sig1"></a>
### <code>PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)
完整签名：closure()；起止行：329–351；访问级别：private；所属类型/上下文：PanelView.dashboardPanel。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14 执行；源码位置 L329–L351：<code>VStack(alignment: .leading, spacing: 14) { ⟶ dashboardHeader ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel#getter#private var dashboardPanel: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview#closure#closure()#callsite#ScrollView</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if !snap.connected { connectionBanner(compact: false) }；if selectingMode {
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.dashboardPanel；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel#getter#private var dashboardPanel: some View { get }。
语法位置：PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14；源码定位 L329–L351。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-dashboardpanel-closure-vstack-alignment-leading-spacing-14-closure-scrollview-closure-sig1"></a>
### <code>PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview#closure#closure()#callsite#ScrollView
完整签名：closure()；起止行：331–350；访问级别：private；所属类型/上下文：PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14。
功能与设计目的：执行父实现体调用点要求的闭包逻辑；源码片段列出调用语句。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview 执行；源码位置 L331–L350：<code>ScrollView { ⟶ VStack(alignment: .leading, spacing: 14) { ⟶ … ⟶ .frame(maxWidth: .infinity, alignment: .leading) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)</code>；框架动态调用：闭包动态调用者未从当前源码调用点确认。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.portFeedback、model.error。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if !snap.connected { connectionBanner(compact: false) }；if selectingMode {
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)。
语法位置：PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview；源码定位 L331–L350。
触发条件：闭包动态调用者未从当前源码调用点确认；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.portFeedback、model.error。。

<a id="sym-panelview-panelview-dashboardpanel-closure-vstack-alignment-leading-spacing-14-closure-scrollview-closure-vstack-alignment-leading-spacing-14-closure-sig1"></a>
### <code>PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview.closure@vstack-alignment-leading-spacing-14</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)
完整签名：closure()；起止行：332–348；访问级别：private；所属类型/上下文：PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview.closure@vstack-alignment-leading-spacing-14 执行；源码位置 L332–L348：<code>VStack(alignment: .leading, spacing: 14) { ⟶ if !snap.connected { connectionBanner(compact: false) } ⟶ … ⟶ if let error = model.error { Text(error).font(Theme.medium).foregroundStyle(.red) } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview#closure#closure()#callsite#ScrollView</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if !snap.connected { connectionBanner(compact: false) }；if selectingMode {
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview#closure#closure()#callsite#ScrollView。
语法位置：PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14.closure@scrollview.closure@vstack-alignment-leading-spacing-14；源码定位 L332–L348。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-dashboardpanel-closure-onchange-of-selectedport-closure-sig1"></a>
### <code>PanelView.dashboardPanel.closure@onchange-of-selectedport</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel.closure@onchange-of-selectedport#closure#closure()#callsite#.onChange(of: selectedPort)
完整签名：closure()；起止行：353–353；访问级别：private；所属类型/上下文：PanelView.dashboardPanel。
功能与设计目的：处理父视图状态变化、生命周期或用户事件，并执行源码中的状态更新/回调。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.dashboardPanel.closure@onchange-of-selectedport 执行；源码位置 L353–L353：<code>.onChange(of: selectedPort) { _, _ in showAllPorts = false }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel#getter#private var dashboardPanel: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 视图或控件事件回调；对应事件发生时执行。
状态与副作用：闭包内状态写入：showAllPorts；模型/回调成员调用：无。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.dashboardPanel；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel#getter#private var dashboardPanel: some View { get }。
语法位置：PanelView.dashboardPanel.closure@onchange-of-selectedport；源码定位 L353–L353。
触发条件：SwiftUI/AppKit 视图或控件事件回调；对应事件发生时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：闭包内状态写入：showAllPorts；模型/回调成员调用：无。。

<a id="sym-panelview-panelview-dashboardheader-closure-hstack-alignment-center-spacing-12-closure-sig1"></a>
### <code>PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12#closure#closure()#callsite#HStack(alignment: .center, spacing: 12)
完整签名：closure()；起止行：357–369；访问级别：private；所属类型/上下文：PanelView.dashboardHeader。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12 执行；源码位置 L357–L369：<code>HStack(alignment: .center, spacing: 12) { ⟶ Text(selectingMode ? "充电模式" : selectingPreview ? "设备预览" : model.device?.profile.shortLabel ?? "实时监测") ⟶ … ⟶ .fixedSize(horizontal: true, vertical: false) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardHeader#getter#private var dashboardHeader: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if !compact { ConnectionBadge(connected: snap.connected).frame(width: 98, height: 30) }
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.dashboardHeader；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardHeader#getter#private var dashboardHeader: some View { get }。
语法位置：PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12；源码定位 L357–L369。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-dashboardheader-closure-hstack-alignment-center-spacing-12-closure-hstack-spacing-12-closure-sig1"></a>
### <code>PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12.closure@hstack-spacing-12</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)
完整签名：closure()；起止行：363–366；访问级别：private；所属类型/上下文：PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12.closure@hstack-spacing-12 执行；源码位置 L363–L366：<code>HStack(spacing: 12) { ⟶ modeEntry ⟶ sceneAction ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12#closure#closure()#callsite#HStack(alignment: .center, spacing: 12)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12#closure#closure()#callsite#HStack(alignment: .center, spacing: 12)。
语法位置：PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12.closure@hstack-spacing-12；源码定位 L363–L366。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-dashboardheader-closure-transaction-closure-sig1"></a>
### <code>PanelView.dashboardHeader.closure@transaction</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardHeader.closure@transaction#closure#closure($0)#callsite#.transaction
完整签名：closure($0)；起止行：371–371；访问级别：private；所属类型/上下文：PanelView.dashboardHeader。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：$0；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.dashboardHeader.closure@transaction 执行；源码位置 L371–L371：<code>.transaction { $0.animation = nil }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardHeader#getter#private var dashboardHeader: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.dashboardHeader；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardHeader#getter#private var dashboardHeader: some View { get }。
语法位置：PanelView.dashboardHeader.closure@transaction；源码定位 L371–L371。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 $0；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。
<a id="sym-panelview-deviceselectionmenu-body-closure-menu-closure-button-model-on-closure-sig1"></a>
### <code>DeviceSelectionMenu.body.closure@menu.closure@button-model-on</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@button-model-on#closure#closure()#callsite#Button("添加设备…") { model.on
完整签名：closure()；起止行：223–223；访问级别：internal；所属类型/上下文：DeviceSelectionMenu.body.closure@menu。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 DeviceSelectionMenu.body.closure@menu.closure@button-model-on 执行；源码位置 L223–L223：<code>Button("添加设备…") { model.onAddDevice?() }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onAddDevice。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：DeviceSelectionMenu.body.closure@menu；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu。
语法位置：DeviceSelectionMenu.body.closure@menu.closure@button-model-on；源码定位 L223–L223。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onAddDevice。。

<a id="sym-panelview-deviceselectionmenu-body-closure-label-closure-sig1"></a>
### <code>DeviceSelectionMenu.body.closure@label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@label#closure#closure()#callsite#} label:
完整签名：closure()；起止行：224–227；访问级别：internal；所属类型/上下文：DeviceSelectionMenu.body。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 DeviceSelectionMenu.body.closure@label 执行；源码位置 L224–L227：<code>} label: { ⟶ Label(model.device?.profile.shortLabel ?? "选择设备", systemImage: "powerplug.portrait") ⟶ .lineLimit(1) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：DeviceSelectionMenu.body；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body#getter#var body: some View { get }。
语法位置：DeviceSelectionMenu.body.closure@label；源码定位 L224–L227。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：device。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-powerreadout-closure-hstack-alignment-firsttextbaseline-spacing-7-closure-sig1"></a>
### <code>PanelView.powerReadout.closure@hstack-alignment-firsttextbaseline-spacing-7</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.powerReadout.closure@hstack-alignment-firsttextbaseline-spacing-7#closure#closure()#callsite#HStack(alignment: .firstTextBaseline, spacing: 7)
完整签名：closure()；起止行：276–285；访问级别：private；所属类型/上下文：PanelView.powerReadout。
功能与设计目的：为父实现体集合/序列操作生成元素映射、谓词或比较结果。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Bool 谓词或比较结果；无匹配项时由调用点决定空值/假值；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.powerReadout.closure@hstack-alignment-firsttextbaseline-spacing-7 执行；源码位置 L276–L285：<code>HStack(alignment: .firstTextBaseline, spacing: 7) { ⟶ Text("实时总输出") ⟶ … ⟶ Text("W").font(Theme.medium).foregroundStyle(.secondary) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.powerReadout#getter#private var powerReadout: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#WattStyle.format(_:)#method#public static func format(_ w: Double) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#Theme.color(_:)#method#static func color(_ value: RGB) -> Color</code>；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步调用。
状态与副作用：不直接写入视图或模型状态；效果为返回调用点要求的结果。
并发及生命周期：父方法当前线程同步调用；集合闭包按元素执行，调用点未标记并发。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：每次调用 O(n)（n 为集合项/采样点数）；额外空间随返回集合或视图树增长，资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.powerReadout；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.powerReadout#getter#private var powerReadout: some View { get }。
语法位置：PanelView.powerReadout.closure@hstack-alignment-firsttextbaseline-spacing-7；源码定位 L276–L285。
触发条件：Swift 标准库集合/序列闭包；所属操作同步调用；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Bool 谓词或比较结果；无匹配项时由调用点决定空值/假值；状态变化：不直接写入视图或模型状态；效果为返回调用点要求的结果。。

<a id="sym-panelview-panelview-body-closure-group-closure-sig1"></a>
### <code>PanelView.body.closure@group</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.body.closure@group#closure#closure()#callsite#Group
完整签名：closure()；起止行：291–293；访问级别：internal；所属类型/上下文：PanelView.body。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.body.closure@group 执行；源码位置 L291–L293：<code>Group { ⟶ if fixedCompactWidth { compactPanel.frame(width: 378) } else { dashboardPanel } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if fixedCompactWidth { compactPanel.frame(width: 378) } else { dashboardPanel }
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.body；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.body#getter#var body: some View { get }。
语法位置：PanelView.body.closure@group；源码定位 L291–L293。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-compactpanel-closure-vstack-alignment-leading-spacing-12-closure-sig1"></a>
### <code>PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)
完整签名：closure()；起止行：299–324；访问级别：private；所属类型/上下文：PanelView.compactPanel。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12 执行；源码位置 L299–L324：<code>VStack(alignment: .leading, spacing: 12) { ⟶ HStack { ⟶ … ⟶ compactActions ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel#getter#private var compactPanel: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@hstack#closure#closure()#callsite#HStack</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0#closure#closure()#callsite#VStack(spacing: 0)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if !snap.connected { connectionBanner(compact: true) }；if port.index != 4 { Divider() }
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactPanel；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel#getter#private var compactPanel: some View { get }。
语法位置：PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12；源码定位 L299–L324。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-compactpanel-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-sig1"></a>
### <code>PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@hstack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@hstack#closure#closure()#callsite#HStack
完整签名：closure()；起止行：300–304；访问级别：private；所属类型/上下文：PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@hstack 执行；源码位置 L300–L304：<code>HStack { ⟶ DeviceSelectionMenu(model: model).font(Theme.medium.weight(.semibold)) ⟶ Spacer() ⟶ ConnectionBadge(connected: snap.connected) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)。
语法位置：PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@hstack；源码定位 L300–L304。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-compactpanel-closure-vstack-alignment-leading-spacing-12-closure-vstack-spacing-0-closure-sig1"></a>
### <code>PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0#closure#closure()#callsite#VStack(spacing: 0)
完整签名：closure()；起止行：307–314；访问级别：private；所属类型/上下文：PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0 执行；源码位置 L307–L314：<code>VStack(spacing: 0) { ⟶ ForEach(snap.ports, id: \.index) { port in ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index#closure#closure(port)#callsite#ForEach(snap.ports, id: \.index)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if port.index != 4 { Divider() }
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)。
语法位置：PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0；源码定位 L307–L314。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-panelview-compactpanel-closure-vstack-alignment-leading-spacing-12-closure-vstack-spacing-0-closure-foreach-snap-ports-id-index-closure-sig1"></a>
### <code>PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index#closure#closure(port)#callsite#ForEach(snap.ports, id: \.index)
完整签名：closure(port)；起止行：308–313；访问级别：private；所属类型/上下文：PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：port；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index 执行；源码位置 L308–L313：<code>ForEach(snap.ports, id: \.index) { port in ⟶ PortMonitorRow(model: model, port: port, expanded: expandedPort == port.index, compact: true) { ⟶ … ⟶ if port.index != 4 { Divider() } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0#closure#closure()#callsite#VStack(spacing: 0)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index.closure@portmonitorrow-model-model-port-port-expanded-expandedport-port-index-compact-true#closure#closure()#callsite#PortMonitorRow(model: model, port: port, expanded: expandedPort == port.index, compact: true)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if port.index != 4 { Divider() }
算法及性能：每次调用 O(n)（n 为集合项/采样点数）；额外空间随返回集合或视图树增长，资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0#closure#closure()#callsite#VStack(spacing: 0)。
语法位置：PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12.closure@vstack-spacing-0.closure@foreach-snap-ports-id-index；源码定位 L308–L313。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 port；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。
<a id="sym-panelview-deviceselectionmenu-body-closure-menu-closure-sig1"></a>
### <code>DeviceSelectionMenu.body.closure@menu</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu
完整签名：closure()；起止行：207–224；访问级别：internal；所属类型/上下文：DeviceSelectionMenu.body。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 DeviceSelectionMenu.body.closure@menu 执行；源码位置 L207–L224：<code>Menu { ⟶ ForEach(model.devices) { choice in ⟶ … ⟶ Button("添加设备…") { model.onAddDevice?() } ⟶ } label: {</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@button-device-profile-enabled-model-ontoggle#closure#closure()#callsite#Button(device.profile.enabled ? "停用这台" : "启用这台") { model.onToggle</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@button-mode#closure#closure()#callsite#Button("改名…") { mode</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@button-model-on#closure#closure()#callsite#Button("添加设备…") { model.on</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@button-model-onpair#closure#closure()#callsite#Button("重新配对这台…") { model.onPair</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@button-role-destructive-model-on#closure#closure()#callsite#Button("忘记这台…", role: .destructive) { model.on</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices#closure#closure(choice)#callsite#ForEach(model.devices)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if let device = model.device {
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：DeviceSelectionMenu.body；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body#getter#var body: some View { get }。
语法位置：DeviceSelectionMenu.body.closure@menu；源码定位 L207–L224。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-deviceselectionmenu-body-closure-menu-closure-foreach-model-devices-closure-sig1"></a>
### <code>DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices#closure#closure(choice)#callsite#ForEach(model.devices)
完整签名：closure(choice)；起止行：208–215；访问级别：internal；所属类型/上下文：DeviceSelectionMenu.body.closure@menu。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：choice；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices 执行；源码位置 L208–L215：<code>ForEach(model.devices) { choice in ⟶ Button { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices.closure@button#closure#closure()#callsite#Button</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices.closure@label#closure#closure()#callsite#} label:</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：每次调用 O(n)（n 为集合项/采样点数）；额外空间随返回集合或视图树增长，资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：DeviceSelectionMenu.body.closure@menu；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu。
语法位置：DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices；源码定位 L208–L215。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 choice；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-deviceselectionmenu-body-closure-menu-closure-foreach-model-devices-closure-button-closure-sig1"></a>
### <code>DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices.closure@button#closure#closure()#callsite#Button
完整签名：closure()；起止行：209–211；访问级别：internal；所属类型/上下文：DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices.closure@button 执行；源码位置 L209–L211：<code>Button { ⟶ model.onSelectDevice?(choice.id) ⟶ } label: {</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices#closure#closure(choice)#callsite#ForEach(model.devices)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onSelectDevice。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices#closure#closure(choice)#callsite#ForEach(model.devices)。
语法位置：DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices.closure@button；源码定位 L209–L211。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：choice。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onSelectDevice。。

<a id="sym-panelview-deviceselectionmenu-body-closure-menu-closure-foreach-model-devices-closure-label-closure-sig1"></a>
### <code>DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices.closure@label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices.closure@label#closure#closure()#callsite#} label:
完整签名：closure()；起止行：211–214；访问级别：internal；所属类型/上下文：DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices.closure@label 执行；源码位置 L211–L214：<code>} label: { ⟶ Label("\(choice.profile.label) · \(choice.status)", ⟶ systemImage: choice.id == model.deviceAddress ? "checkmark" : "powerplug.portrait") ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices#closure#closure(choice)#callsite#ForEach(model.devices)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices#closure#closure(choice)#callsite#ForEach(model.devices)。
语法位置：DeviceSelectionMenu.body.closure@menu.closure@foreach-model-devices.closure@label；源码定位 L211–L214。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：choice。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-panelview-deviceselectionmenu-body-closure-menu-closure-button-model-onpair-closure-sig1"></a>
### <code>DeviceSelectionMenu.body.closure@menu.closure@button-model-onpair</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@button-model-onpair#closure#closure()#callsite#Button("重新配对这台…") { model.onPair
完整签名：closure()；起止行：218–218；访问级别：internal；所属类型/上下文：DeviceSelectionMenu.body.closure@menu。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 DeviceSelectionMenu.body.closure@menu.closure@button-model-onpair 执行；源码位置 L218–L218：<code>Button("重新配对这台…") { model.onPair?() }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onPair。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：DeviceSelectionMenu.body.closure@menu；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu。
语法位置：DeviceSelectionMenu.body.closure@menu.closure@button-model-onpair；源码定位 L218–L218。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onPair。。

<a id="sym-panelview-deviceselectionmenu-body-closure-menu-closure-button-mode-closure-sig1"></a>
### <code>DeviceSelectionMenu.body.closure@menu.closure@button-mode</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@button-mode#closure#closure()#callsite#Button("改名…") { mode
完整签名：closure()；起止行：219–219；访问级别：internal；所属类型/上下文：DeviceSelectionMenu.body.closure@menu。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 DeviceSelectionMenu.body.closure@menu.closure@button-mode 执行；源码位置 L219–L219：<code>Button("改名…") { model.onRenameDevice?() }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onRenameDevice。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：DeviceSelectionMenu.body.closure@menu；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu。
语法位置：DeviceSelectionMenu.body.closure@menu.closure@button-mode；源码定位 L219–L219。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onRenameDevice。。

<a id="sym-panelview-deviceselectionmenu-body-closure-menu-closure-button-device-profile-enabled-model-ontoggle-closure-sig1"></a>
### <code>DeviceSelectionMenu.body.closure@menu.closure@button-device-profile-enabled-model-ontoggle</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@button-device-profile-enabled-model-ontoggle#closure#closure()#callsite#Button(device.profile.enabled ? "停用这台" : "启用这台") { model.onToggle
完整签名：closure()；起止行：220–220；访问级别：internal；所属类型/上下文：DeviceSelectionMenu.body.closure@menu。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 DeviceSelectionMenu.body.closure@menu.closure@button-device-profile-enabled-model-ontoggle 执行；源码位置 L220–L220：<code>Button(device.profile.enabled ? "停用这台" : "启用这台") { model.onToggleDevice?() }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onToggleDevice。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：DeviceSelectionMenu.body.closure@menu；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu。
语法位置：DeviceSelectionMenu.body.closure@menu.closure@button-device-profile-enabled-model-ontoggle；源码定位 L220–L220。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：device。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onToggleDevice。。

<a id="sym-panelview-deviceselectionmenu-body-closure-menu-closure-button-role-destructive-model-on-closure-sig1"></a>
### <code>DeviceSelectionMenu.body.closure@menu.closure@button-role-destructive-model-on</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu.closure@button-role-destructive-model-on#closure#closure()#callsite#Button("忘记这台…", role: .destructive) { model.on
完整签名：closure()；起止行：221–221；访问级别：internal；所属类型/上下文：DeviceSelectionMenu.body.closure@menu。
功能与设计目的：实现控件激活时的模型回调或 ViewState 更新；具体语句见源码定位。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 DeviceSelectionMenu.body.closure@menu.closure@button-role-destructive-model-on 执行；源码位置 L221–L221：<code>Button("忘记这台…", role: .destructive) { model.onForgetDevice?() }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action；用户激活控件时执行。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onForgetDevice。
并发及生命周期：由 SwiftUI/AppKit 在对应视图事件或控件操作时调用；源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：DeviceSelectionMenu.body.closure@menu；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu。
语法位置：DeviceSelectionMenu.body.closure@menu.closure@button-role-destructive-model-on；源码定位 L221–L221。
触发条件：SwiftUI Button action；用户激活控件时执行；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.onForgetDevice。。
<a id="sym-panelview-panelmodel-flushcapturewrites-closure-capturesqueue-sync-closure-sig1"></a>
### <code>PanelModel.flushCaptureWrites().closure@capturesqueue-sync</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.flushCaptureWrites().closure@capturesqueue-sync#closure#closure()#callsite#capturesQueue.sync
完整签名：closure()；起止行：111–111；访问级别：internal；所属类型/上下文：PanelModel.flushCaptureWrites()。
功能与设计目的：作为串行文件队列同步屏障，等待此前归档写入完成。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelModel.flushCaptureWrites().closure@capturesqueue-sync 执行；源码位置 L111–L111：<code>capturesQueue.sync {}</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.flushCaptureWrites()#method#func flushCaptureWrites()</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：闭包动态调用者未从当前源码调用点确认。
状态与副作用：同步等待串行 capturesQueue 前序任务完成；闭包体为空。
并发及生命周期：调用线程同步等待串行 capturesQueue；空闭包仅作队列屏障。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.flushCaptureWrites()；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.flushCaptureWrites()#method#func flushCaptureWrites()。
语法位置：PanelModel.flushCaptureWrites().closure@capturesqueue-sync；源码定位 L111–L111。
触发条件：闭包动态调用者未从当前源码调用点确认；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：同步等待串行 capturesQueue 前序任务完成；闭包体为空。。

<a id="sym-panelview-panelmodel-deletecapture-closure-capturesqueue-async-closure-sig1"></a>
### <code>PanelModel.deleteCapture(_:).closure@capturesqueue-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async
完整签名：closure()；起止行：115–156；访问级别：internal；所属类型/上下文：PanelModel.deleteCapture(_:)。
功能与设计目的：在串行 utility 队列删除报告文件，依据删除结果更新内存归档。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码以 do/catch 将归档操作错误转为 archiveError。
实现流程：按调用点 PanelModel.deleteCapture(_:).closure@capturesqueue-async 执行；源码位置 L115–L156：<code>capturesQueue.async { [self] in ⟶ let recordIDs = Set(results.map(\.id)) ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:)#method#func deleteCapture(_ results: [CaptureResult])</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async#occurrence#2</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@let-archiveexists-archivefiles-contains#closure#closure($0)#callsite#let archiveExists = archiveFiles.contains</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@let-archivefiles-json-json-gz-map#closure#closure($0)#callsite#let archiveFiles = ["json", "json.gz"].map</code>；框架动态调用：闭包动态调用者未从当前源码调用点确认。
状态与副作用：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。
并发及生命周期：在 PanelModel.capturesQueue 串行 utility 队列执行；队列持有闭包至任务完成。
边界条件：if FileManager.default.fileExists(atPath: file.path) {；if removed { deletedIDs.insert(id) }
算法及性能：随归档文件数或记录数线性增长；磁盘耗时与峰值内存未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.deleteCapture(_:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:)#method#func deleteCapture(_ results: [CaptureResult])。
语法位置：PanelModel.deleteCapture(_:).closure@capturesqueue-async；源码定位 L115–L156。
触发条件：闭包动态调用者未从当前源码调用点确认；属于源码调用语义，未作为运行结果验证。
捕获值：self（显式 capture list）；results。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。。

<a id="sym-panelview-panelmodel-deletecapture-closure-capturesqueue-async-closure-let-archivefiles-json-json-gz-map-closure-sig1"></a>
### <code>PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@let-archivefiles-json-json-gz-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@let-archivefiles-json-json-gz-map#closure#closure($0)#callsite#let archiveFiles = ["json", "json.gz"].map
完整签名：closure($0)；起止行：118–120；访问级别：internal；所属类型/上下文：PanelModel.deleteCapture(_:).closure@capturesqueue-async。
功能与设计目的：把归档 ID 映射为 JSON 与 gzip 文件 URL。
输入参数：索引参数：$0；外层引用见“捕获值”。
返回值与错误：映射元素类型由调用点及闭包末表达式推断；无 throws 声明；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@let-archivefiles-json-json-gz-map 执行；源码位置 L118–L120：<code>let archiveFiles = ["json", "json.gz"].map { ⟶ capturesDirectory.appendingPathComponent(archiveID + "." + $0) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步调用。
状态与副作用：不直接写入视图或模型状态；效果为返回调用点要求的结果。
并发及生命周期：父方法当前线程同步调用；集合闭包按元素执行，调用点未标记并发。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：每次调用 O(n)（n 为集合项/采样点数）；额外空间随返回集合或视图树增长，资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.deleteCapture(_:).closure@capturesqueue-async；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async。
语法位置：PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@let-archivefiles-json-json-gz-map；源码定位 L118–L120。
触发条件：Swift 标准库集合/序列闭包；所属操作同步调用；属于源码调用语义，未作为运行结果验证。
捕获值：archiveID。
输入、输出与状态变化：输入 $0；返回语义：映射元素类型由调用点及闭包末表达式推断；无 throws 声明；状态变化：不直接写入视图或模型状态；效果为返回调用点要求的结果。。

<a id="sym-panelview-panelmodel-deletecapture-closure-capturesqueue-async-closure-let-archiveexists-archivefiles-contains-closure-sig1"></a>
### <code>PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@let-archiveexists-archivefiles-contains</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@let-archiveexists-archivefiles-contains#closure#closure($0)#callsite#let archiveExists = archiveFiles.contains
完整签名：closure($0)；起止行：121–121；访问级别：internal；所属类型/上下文：PanelModel.deleteCapture(_:).closure@capturesqueue-async。
功能与设计目的：判定报告归档 JSON 或 gzip 文件是否存在。
输入参数：索引参数：$0；外层引用见“捕获值”。
返回值与错误：Bool 谓词或比较结果；无匹配项时由调用点决定空值/假值；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@let-archiveexists-archivefiles-contains 执行；源码位置 L121–L121：<code>let archiveExists = archiveFiles.contains { FileManager.default.fileExists(atPath: $0.path) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步调用。
状态与副作用：不直接写入视图或模型状态；效果为返回调用点要求的结果。
并发及生命周期：父方法当前线程同步调用；集合闭包按元素执行，调用点未标记并发。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：每次调用 O(n)（n 为集合项/采样点数）；额外空间随返回集合或视图树增长，资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.deleteCapture(_:).closure@capturesqueue-async；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async。
语法位置：PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@let-archiveexists-archivefiles-contains；源码定位 L121–L121。
触发条件：Swift 标准库集合/序列闭包；所属操作同步调用；属于源码调用语义，未作为运行结果验证。
捕获值：archiveFiles。
输入、输出与状态变化：输入 $0；返回语义：Bool 谓词或比较结果；无匹配项时由调用点决定空值/假值；状态变化：不直接写入视图或模型状态；效果为返回调用点要求的结果。。

<a id="sym-panelview-panelmodel-deletecapture-closure-capturesqueue-async-closure-dispatchqueue-main-async-closure-sig1"></a>
### <code>PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async
完整签名：closure()；起止行：144–147；访问级别：internal；所属类型/上下文：PanelModel.deleteCapture(_:).closure@capturesqueue-async。
功能与设计目的：按文件删除结果更新 captures 与 archiveError。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async 执行；源码位置 L144–L147：<code>DispatchQueue.main.async { ⟶ self.captures.removeAll { recordIDs.contains($0.id) } ⟶ self.archiveError = nil ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall#closure#closure($0)#callsite#self.captures.removeAll</code>；框架动态调用：DispatchQueue 闭包；在对应 async/sync 队列操作触发时执行。
状态与副作用：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。
并发及生命周期：由 GCD 异步投递主队列；完成后释放闭包。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.deleteCapture(_:).closure@capturesqueue-async；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async。
语法位置：PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async；源码定位 L144–L147。
触发条件：DispatchQueue 闭包；在对应 async/sync 队列操作触发时执行；属于源码调用语义，未作为运行结果验证。
捕获值：recordIDs。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。。

<a id="sym-panelview-panelmodel-deletecapture-closure-capturesqueue-async-closure-dispatchqueue-main-async-closure-self-captures-removeall-closure-sig1"></a>
### <code>PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall#closure#closure($0)#callsite#self.captures.removeAll
完整签名：closure($0)；起止行：145–145；访问级别：internal；所属类型/上下文：PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async。
功能与设计目的：从内存归档移除 ID 命中的记录，更新成功或部分失败路径的列表。
输入参数：索引参数：$0；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall 执行；源码位置 L145–L145：<code>self.captures.removeAll { recordIDs.contains($0.id) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：闭包动态调用者未从当前源码调用点确认。
状态与副作用：修改 PanelModel.captures，删除 ID 命中的 CaptureResult。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：随归档文件数或记录数线性增长；磁盘耗时与峰值内存未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async#occurrence#2。
语法位置：PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall；源码定位 L145–L145。
触发条件：闭包动态调用者未从当前源码调用点确认；属于源码调用语义，未作为运行结果验证。
捕获值：recordIDs。
输入、输出与状态变化：输入 $0；返回语义：Void；由状态或队列操作表达结果；状态变化：修改 PanelModel.captures，删除 ID 命中的 CaptureResult。。

<a id="sym-panelview-panelmodel-deletecapture-closure-capturesqueue-async-closure-dispatchqueue-main-async-closure-sig2"></a>
### <code>PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async#occurrence#2
完整签名：closure()；起止行：151–154；访问级别：internal；所属类型/上下文：PanelModel.deleteCapture(_:).closure@capturesqueue-async。
功能与设计目的：按文件删除结果更新 captures 与 archiveError。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async 执行；源码位置 L151–L154：<code>DispatchQueue.main.async { ⟶ self.captures.removeAll { removed.contains($0.id) } ⟶ self.archiveError = "删除采集记录失败：\(message)" ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall#closure#closure($0)#callsite#self.captures.removeAll#occurrence#2</code>；框架动态调用：DispatchQueue 闭包；在对应 async/sync 队列操作触发时执行。
状态与副作用：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。
并发及生命周期：由 GCD 异步投递主队列；完成后释放闭包。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.deleteCapture(_:).closure@capturesqueue-async；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async。
语法位置：PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async；源码定位 L151–L154。
触发条件：DispatchQueue 闭包；在对应 async/sync 队列操作触发时执行；属于源码调用语义，未作为运行结果验证。
捕获值：removed、message。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。。

<a id="sym-panelview-panelmodel-deletecapture-closure-capturesqueue-async-closure-dispatchqueue-main-async-closure-self-captures-removeall-closure-sig2"></a>
### <code>PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall#closure#closure($0)#callsite#self.captures.removeAll#occurrence#2
完整签名：closure($0)；起止行：152–152；访问级别：internal；所属类型/上下文：PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async。
功能与设计目的：从内存归档移除 ID 命中的记录，更新成功或部分失败路径的列表。
输入参数：索引参数：$0；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall 执行；源码位置 L152–L152：<code>self.captures.removeAll { removed.contains($0.id) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async#occurrence#2</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：闭包动态调用者未从当前源码调用点确认。
状态与副作用：修改 PanelModel.captures，删除 ID 命中的 CaptureResult。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：随归档文件数或记录数线性增长；磁盘耗时与峰值内存未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async#occurrence#2。
语法位置：PanelModel.deleteCapture(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall；源码定位 L152–L152。
触发条件：闭包动态调用者未从当前源码调用点确认；属于源码调用语义，未作为运行结果验证。
捕获值：removed。
输入、输出与状态变化：输入 $0；返回语义：Void；由状态或队列操作表达结果；状态变化：修改 PanelModel.captures，删除 ID 命中的 CaptureResult。。
## 闭包实现体

<a id="sym-panelview-panelmodel-ispresenting-closure-nsapp-isactive-nsapp-windows-contains-closure-sig1"></a>
### <code>PanelModel.isPresenting.closure@nsapp-isactive-nsapp-windows-contains</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.isPresenting.closure@nsapp-isactive-nsapp-windows-contains#closure#closure($0)#callsite#NSApp.isActive && NSApp.windows.contains
完整签名：closure($0)；起止行：59–61；访问级别：internal；所属类型/上下文：PanelModel.isPresenting。
功能与设计目的：筛选 NSApp.windows，判断是否存在可接收显示更新的窗口。
输入参数：索引参数：$0；外层引用见“捕获值”。
返回值与错误：Bool 谓词或比较结果；无匹配项时由调用点决定空值/假值；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelModel.isPresenting.closure@nsapp-isactive-nsapp-windows-contains 执行；源码位置 L59–L61：<code>NSApp.isActive && NSApp.windows.contains { ⟶ $0.canBecomeKey && !$0.isMiniaturized && $0.occlusionState.contains(.visible) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.isPresenting#getter#static var isPresenting: Bool { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步调用。
状态与副作用：不直接写入视图或模型状态；效果为返回调用点要求的结果。
并发及生命周期：父方法当前线程同步调用；集合闭包按元素执行，调用点未标记并发。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：每次调用 O(n)（n 为集合项/采样点数）；额外空间随返回集合或视图树增长，资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.isPresenting；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.isPresenting#getter#static var isPresenting: Bool { get }。
语法位置：PanelModel.isPresenting.closure@nsapp-isactive-nsapp-windows-contains；源码定位 L59–L61。
触发条件：Swift 标准库集合/序列闭包；所属操作同步调用；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 $0；返回语义：Bool 谓词或比较结果；无匹配项时由调用点决定空值/假值；状态变化：不直接写入视图或模型状态；效果为返回调用点要求的结果。。

<a id="sym-panelview-panelmodel-loadcaptures-closure-capturesqueue-async-closure-sig1"></a>
### <code>PanelModel.loadCaptures().closure@capturesqueue-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures().closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async
完整签名：closure()；起止行：65–80；访问级别：internal；所属类型/上下文：PanelModel.loadCaptures()。
功能与设计目的：在串行 utility 队列创建采集目录、读取归档，并将成功/失败结果交给主队列发布。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码以 do/catch 将归档操作错误转为 archiveError。
实现流程：按调用点 PanelModel.loadCaptures().closure@capturesqueue-async 执行；源码位置 L65–L80：<code>capturesQueue.async { [self] in ⟶ do { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures()#method#func loadCaptures()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:)#method#public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures().closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures().closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async#occurrence#2</code>；框架动态调用：闭包动态调用者未从当前源码调用点确认。
状态与副作用：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。
并发及生命周期：在 PanelModel.capturesQueue 串行 utility 队列执行；队列持有闭包至任务完成。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：随归档文件数或记录数线性增长；磁盘耗时与峰值内存未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.loadCaptures()；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures()#method#func loadCaptures()。
语法位置：PanelModel.loadCaptures().closure@capturesqueue-async；源码定位 L65–L80。
触发条件：闭包动态调用者未从当前源码调用点确认；属于源码调用语义，未作为运行结果验证。
捕获值：self（显式 capture list）。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。。

<a id="sym-panelview-panelmodel-loadcaptures-closure-capturesqueue-async-closure-dispatchqueue-main-async-closure-sig1"></a>
### <code>PanelModel.loadCaptures().closure@capturesqueue-async.closure@dispatchqueue-main-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures().closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async
完整签名：closure()；起止行：72–75；访问级别：internal；所属类型/上下文：PanelModel.loadCaptures().closure@capturesqueue-async。
功能与设计目的：把归档记录及不可读文件提示写入 PanelModel。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelModel.loadCaptures().closure@capturesqueue-async.closure@dispatchqueue-main-async 执行；源码位置 L72–L75：<code>DispatchQueue.main.async { ⟶ self.captures = loaded.records ⟶ self.archiveError = warning ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures().closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：DispatchQueue 闭包；在对应 async/sync 队列操作触发时执行。
状态与副作用：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。
并发及生命周期：由 GCD 异步投递主队列；完成后释放闭包。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.loadCaptures().closure@capturesqueue-async；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures().closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async。
语法位置：PanelModel.loadCaptures().closure@capturesqueue-async.closure@dispatchqueue-main-async；源码定位 L72–L75。
触发条件：DispatchQueue 闭包；在对应 async/sync 队列操作触发时执行；属于源码调用语义，未作为运行结果验证。
捕获值：loaded、warning。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。。

<a id="sym-panelview-panelmodel-loadcaptures-closure-capturesqueue-async-closure-dispatchqueue-main-async-closure-sig2"></a>
### <code>PanelModel.loadCaptures().closure@capturesqueue-async.closure@dispatchqueue-main-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures().closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async#occurrence#2
完整签名：closure()；起止行：78–78；访问级别：internal；所属类型/上下文：PanelModel.loadCaptures().closure@capturesqueue-async。
功能与设计目的：把归档记录及不可读文件提示写入 PanelModel。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelModel.loadCaptures().closure@capturesqueue-async.closure@dispatchqueue-main-async 执行；源码位置 L78–L78：<code>DispatchQueue.main.async { self.archiveError = "读取采集记录失败：\(message)" }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures().closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：DispatchQueue 闭包；在对应 async/sync 队列操作触发时执行。
状态与副作用：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。
并发及生命周期：由 GCD 异步投递主队列；完成后释放闭包。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.loadCaptures().closure@capturesqueue-async；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures().closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async。
语法位置：PanelModel.loadCaptures().closure@capturesqueue-async.closure@dispatchqueue-main-async；源码定位 L78–L78。
触发条件：DispatchQueue 闭包；在对应 async/sync 队列操作触发时执行；属于源码调用语义，未作为运行结果验证。
捕获值：message。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。。

<a id="sym-panelview-panelmodel-savecaptures-closure-capturesqueue-async-closure-sig1"></a>
### <code>PanelModel.saveCaptures(_:).closure@capturesqueue-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async
完整签名：closure()；起止行：86–107；访问级别：internal；所属类型/上下文：PanelModel.saveCaptures(_:)。
功能与设计目的：在串行 utility 队列编码归档、原子写 JSON 并压缩；完成结果交由主队列发布。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码以 do/catch 将归档操作错误转为 archiveError。
实现流程：按调用点 PanelModel.saveCaptures(_:).closure@capturesqueue-async 执行；源码位置 L86–L107：<code>capturesQueue.async { [self] in ⟶ do { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:)#method#func saveCaptures(_ records: [CaptureResult])</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async#occurrence#2</code>；框架动态调用：闭包动态调用者未从当前源码调用点确认。
状态与副作用：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。
并发及生命周期：在 PanelModel.capturesQueue 串行 utility 队列执行；队列持有闭包至任务完成。
边界条件：guard gzip.terminationStatus == 0 else { throw CocoaError(.fileWriteUnknown) }
算法及性能：随归档文件数或记录数线性增长；磁盘耗时与峰值内存未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.saveCaptures(_:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:)#method#func saveCaptures(_ records: [CaptureResult])。
语法位置：PanelModel.saveCaptures(_:).closure@capturesqueue-async；源码定位 L86–L107。
触发条件：闭包动态调用者未从当前源码调用点确认；属于源码调用语义，未作为运行结果验证。
捕获值：self（显式 capture list）；file、ids、records。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。。

<a id="sym-panelview-panelmodel-savecaptures-closure-capturesqueue-async-closure-dispatchqueue-main-async-closure-sig1"></a>
### <code>PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async
完整签名：closure()；起止行：98–102；访问级别：internal；所属类型/上下文：PanelModel.saveCaptures(_:).closure@capturesqueue-async。
功能与设计目的：替换同 ID 记录、置顶新记录并清除归档错误。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async 执行；源码位置 L98–L102：<code>DispatchQueue.main.async { ⟶ self.captures.removeAll { ids.contains($0.id) } ⟶ self.captures.insert(contentsOf: records, at: 0) ⟶ self.archiveError = nil ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall#closure#closure($0)#callsite#self.captures.removeAll</code>；框架动态调用：DispatchQueue 闭包；在对应 async/sync 队列操作触发时执行。
状态与副作用：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。
并发及生命周期：由 GCD 异步投递主队列；完成后释放闭包。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.saveCaptures(_:).closure@capturesqueue-async；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async。
语法位置：PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async；源码定位 L98–L102。
触发条件：DispatchQueue 闭包；在对应 async/sync 队列操作触发时执行；属于源码调用语义，未作为运行结果验证。
捕获值：ids、records。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。。

<a id="sym-panelview-panelmodel-savecaptures-closure-capturesqueue-async-closure-dispatchqueue-main-async-closure-self-captures-removeall-closure-sig1"></a>
### <code>PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall#closure#closure($0)#callsite#self.captures.removeAll
完整签名：closure($0)；起止行：99–99；访问级别：internal；所属类型/上下文：PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async。
功能与设计目的：从内存归档移除 ID 命中的记录，更新成功或部分失败路径的列表。
输入参数：索引参数：$0；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall 执行；源码位置 L99–L99：<code>self.captures.removeAll { ids.contains($0.id) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：闭包动态调用者未从当前源码调用点确认。
状态与副作用：修改 PanelModel.captures，删除 ID 命中的 CaptureResult。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：随归档文件数或记录数线性增长；磁盘耗时与峰值内存未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async#occurrence#2。
语法位置：PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async.closure@self-captures-removeall；源码定位 L99–L99。
触发条件：闭包动态调用者未从当前源码调用点确认；属于源码调用语义，未作为运行结果验证。
捕获值：ids。
输入、输出与状态变化：输入 $0；返回语义：Void；由状态或队列操作表达结果；状态变化：修改 PanelModel.captures，删除 ID 命中的 CaptureResult。。

<a id="sym-panelview-panelmodel-savecaptures-closure-capturesqueue-async-closure-dispatchqueue-main-async-closure-sig2"></a>
### <code>PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async#occurrence#2
完整签名：closure()；起止行：105–105；访问级别：internal；所属类型/上下文：PanelModel.saveCaptures(_:).closure@capturesqueue-async。
功能与设计目的：替换同 ID 记录、置顶新记录并清除归档错误。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：Void；由状态或队列操作表达结果；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async 执行；源码位置 L105–L105：<code>DispatchQueue.main.async { self.archiveError = "保存采集记录失败：\(message)" }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：DispatchQueue 闭包；在对应 async/sync 队列操作触发时执行。
状态与副作用：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。
并发及生命周期：由 GCD 异步投递主队列；完成后释放闭包。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PanelModel.saveCaptures(_:).closure@capturesqueue-async；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async。
语法位置：PanelModel.saveCaptures(_:).closure@capturesqueue-async.closure@dispatchqueue-main-async；源码定位 L105–L105。
触发条件：DispatchQueue 闭包；在对应 async/sync 队列操作触发时执行；属于源码调用语义，未作为运行结果验证。
捕获值：message。
输入、输出与状态变化：输入 无显式参数；返回语义：Void；由状态或队列操作表达结果；状态变化：提交/执行对应队列工作；文件写入或 ObservableObject 更新见源码流程。。

<a id="sym-panelview-panelmodel-init-capturesdirectory-initializer-sig1"></a>
### <code>PanelModel.init(capturesDirectory:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.init(capturesDirectory:)#initializer#init(capturesDirectory: URL = AppSettings.directory.appendingPathComponent("Captures", isDirectory: true))
完整签名：init(capturesDirectory: URL = AppSettings.directory.appendingPathComponent("Captures", isDirectory: true))；起止行：53–55；访问级别：internal；所属类型：PanelModel。
功能与设计目的：设置采集目录；建立串行 utility 文件队列和图表缓存。
输入参数：可选 URL，默认 Application Support/Captures。
返回值与错误：PanelModel；不抛错。
实现流程：保存 capturesDirectory。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：初始化内存队列和 PowerChartProjectionCache。
并发及生命周期：对象生命周期内复用串行队列。
边界条件：允许调用方提供目录。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-ispresenting-getter-sig1"></a>
### <code>PanelModel.isPresenting</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.isPresenting#getter#static var isPresenting: Bool { get }
完整签名：static var isPresenting: Bool { get }；起止行：58–62；访问级别：internal；所属类型：PanelModel。
功能与设计目的：判断应用前台是否有可接收显示更新的窗口。
输入参数：NSApp 状态与 windows。
返回值与错误：Bool。
实现流程：要求 NSApp.isActive 且存在 canBecomeKey、非 miniaturized、occlusion visible 的窗口。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.isPresenting.closure@nsapp-isactive-nsapp-windows-contains#closure#closure($0)#callsite#NSApp.isActive && NSApp.windows.contains</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步读取 AppKit 状态。
边界条件：窗口需可成为 key、未最小化且可见。
算法及性能：O(w)，w 为 NSApp.windows 数。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-loadcaptures-method-sig1"></a>
### <code>PanelModel.loadCaptures()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures()#method#func loadCaptures()
完整签名：func loadCaptures()；起止行：64–81；访问级别：internal；所属类型：PanelModel。
功能与设计目的：异步读取本机采集归档并发布条目或错误。
输入参数：无。
返回值与错误：Void；错误转换为 archiveError。
实现流程：capturesQueue.async；创建目录并设 0700 权限；CaptureArchiveReader.read；主队列写 captures 与不可读警告；catch 后主队列写读取失败文本。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:)#method#public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures().closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：读取采集文件；更新 captures/archiveError。
并发及生命周期：串行 utility queue 读盘；DispatchQueue.main.async 更新 ObservableObject。
边界条件：unreadable>0 时保留数据并显示数量；异常写入错误提示。
算法及性能：读取/解析成本随文件数和字节量增长；耗时/内存未实测。
需求及验证证据：需求编号：R-11；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-savecaptures-method-sig1"></a>
### <code>PanelModel.saveCaptures(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:)#method#func saveCaptures(_ records: [CaptureResult])
完整签名：func saveCaptures(_ records: [CaptureResult])；起止行：83–108；访问级别：internal；所属类型：PanelModel。
功能与设计目的：异步原子写 JSON、压缩为 gzip，并更新内存归档。
输入参数：要保存的 CaptureResult 数组。
返回值与错误：Void；错误转换为 archiveError。
实现流程：计算 archive 文件名和 id 集；串行队列创建/设权限；JSONEncoder 编码并 atomic 写入；启动 /usr/bin/gzip -f 并 wait；成功时主队列替换同 id 旧项并置顶；catch 写错误。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.saveCaptures(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：写 JSON、由 gzip 替换为压缩文件；更新 captures/archiveError。
并发及生命周期：文件操作在 capturesQueue；模型状态回主队列；waitUntilExit 阻塞该串行队列任务。
边界条件：gzip 非零退出码转 CocoaError(.fileWriteUnknown)；写失败不报告成功。
算法及性能：编码/压缩随记录数与采样数增长；耗时资源未实测。
需求及验证证据：需求编号：R-11；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-flushcapturewrites-method-sig1"></a>
### <code>PanelModel.flushCaptureWrites()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.flushCaptureWrites()#method#func flushCaptureWrites()
完整签名：func flushCaptureWrites()；起止行：110–112；访问级别：internal；所属类型：PanelModel。
功能与设计目的：等待此前串行归档写任务完成。
输入参数：无。
返回值与错误：Void。
实现流程：在 capturesQueue 上执行 sync 空块，作为队列屏障。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.flushCaptureWrites().closure@capturesqueue-sync#closure#closure()#callsite#capturesQueue.sync</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：同步等待队列中先前任务结束。
并发及生命周期：调用线程阻塞至队列到达屏障。
边界条件：不刷新队列之后提交的任务。
算法及性能：等待时间取决于排队任务；自身 O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-deletecapture-method-sig1"></a>
### <code>PanelModel.deleteCapture(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:)#method#func deleteCapture(_ results: [CaptureResult])
完整签名：func deleteCapture(_ results: [CaptureResult])；起止行：114–157；访问级别：internal；所属类型：PanelModel。
功能与设计目的：异步删除选中归档记录文件及组级归档文件。
输入参数：要删的 CaptureResult 数组。
返回值与错误：Void；异常写 archiveError。
实现流程：串行队列算 ids/archiveID/文件名；逐 id 删除 json/json.gz；删除组级 archive json/json.gz；若全未找到抛 fileNoSuchFile；成功主队列清除 captures/error；失败按 archiveExists 决定已删 id 集并发布错误。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.deleteCapture(_:).closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：删除本机文件；更新 captures/archiveError。
并发及生命周期：删除在 capturesQueue；模型状态在主队列。
边界条件：记录级文件与组文件分别检查；异常后根据实际删除情况保留 UI 一致性。
算法及性能：O(r) 文件探测/删除，r 为 results 数。
需求及验证证据：需求编号：R-11；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-setcapturereportorder-method-sig1"></a>
### <code>PanelModel.setCaptureReportOrder(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.setCaptureReportOrder(_:)#method#func setCaptureReportOrder(_ order: [String])
完整签名：func setCaptureReportOrder(_ order: [String])；起止行：159–162；访问级别：internal；所属类型：PanelModel。
功能与设计目的：更新报告顺序并通知持久化回调。
输入参数：归档 ID 顺序数组。
返回值与错误：Void。
实现流程：写 captureReportOrder；调用可选 onCaptureReportOrderChanged。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：更新 Published 状态并可能写设置文件。
并发及生命周期：调用方 UI 主线程。
边界条件：空数组表示采用默认顺序。
算法及性能：O(1) 赋值引用语义数组，复制成本由 Swift 值语义实现决定。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-reconnect-method-sig1"></a>
### <code>PanelModel.reconnect()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.reconnect()#method#func reconnect()
完整签名：func reconnect()；起止行：164–164；访问级别：internal；所属类型：PanelModel。
功能与设计目的：转发重新连接请求。
输入参数：无。
返回值与错误：Void。
实现流程：调用可选 onReconnect。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：可能触发设备重连。
并发及生命周期：同步发起回调。
边界条件：回调 nil 时无操作。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-setport-method-sig1"></a>
### <code>PanelModel.setPort(_:_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.setPort(_:_:)#method#func setPort(_ index: Int, _ enabled: Bool)
完整签名：func setPort(_ index: Int, _ enabled: Bool)；起止行：165–167；访问级别：internal；所属类型：PanelModel。
功能与设计目的：转发 USB 端口供电开关请求。
输入参数：零基 index 与 enabled。
返回值与错误：Void。
实现流程：调用可选 onSetPort(index,enabled)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：发起设备控制回调，不直接修改 snapshot。
并发及生命周期：同步发起；设备命令异步在 TrayController。
边界条件：索引约定来自 PortSlot.zeroBasedIndex。
算法及性能：O(1)。
需求及验证证据：需求编号：R-06；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-setscene-method-sig1"></a>
### <code>PanelModel.setScene(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.setScene(_:)#method#func setScene(_ mode: Int)
完整签名：func setScene(_ mode: Int)；起止行：168–170；访问级别：internal；所属类型：PanelModel。
功能与设计目的：转发充电模式选择请求。
输入参数：模式整数。
返回值与错误：Void。
实现流程：调用可选 onSetScene(mode)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：发起模式控制请求；高亮由后续快照更新。
并发及生命周期：同步回调，设备往返异步。
边界条件：模式合法范围由 SceneMode/设备层处理。
算法及性能：O(1)。
需求及验证证据：需求编号：R-07；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-togglepin-method-sig1"></a>
### <code>PanelModel.togglePin()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.togglePin()#method#func togglePin()
完整签名：func togglePin()；起止行：171–174；访问级别：internal；所属类型：PanelModel。
功能与设计目的：切换菜单栏弹出面板固定行为。
输入参数：无。
返回值与错误：Void。
实现流程：pinned.toggle；调用 onPinChanged(pinned)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：更新 pinned 并改变 NSPopover.behavior。
并发及生命周期：UI action 同步。
边界条件：无。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-setpollinterval-method-sig1"></a>
### <code>PanelModel.setPollInterval(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.setPollInterval(_:)#method#func setPollInterval(_ value: Double)
完整签名：func setPollInterval(_ value: Double)；起止行：175–178；访问级别：internal；所属类型：PanelModel。
功能与设计目的：更新读取间隔并转发持久化/设备轮询回调。
输入参数：秒数 Double。
返回值与错误：Void。
实现流程：赋 pollInterval；调用 onPollIntervalChanged。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：Published 值变化；外层可写设置并更新现有 DeviceSession。
并发及生命周期：主线程写状态；设备侧 interval 经 Task 异步设置。
边界条件：值域由 Picker 提供 1/2/3/5/10 秒。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-setchartseconds-method-sig1"></a>
### <code>PanelModel.setChartSeconds(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.setChartSeconds(_:)#method#func setChartSeconds(_ value: Int)
完整签名：func setChartSeconds(_ value: Int)；起止行：179–182；访问级别：internal；所属类型：PanelModel。
功能与设计目的：更新曲线可见时间范围并转发持久化回调。
输入参数：秒数。
返回值与错误：Void。
实现流程：赋 chartSeconds；调用 onChartSecondsChanged。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：更新 Published 值，外层可能保存设置。
并发及生命周期：UI 主线程。
边界条件：预设 60/300/900/1800 秒。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-setclassicdeviceview-method-sig1"></a>
### <code>PanelModel.setClassicDeviceView(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.setClassicDeviceView(_:)#method#func setClassicDeviceView(_ value: Bool)
完整签名：func setClassicDeviceView(_ value: Bool)；起止行：183–186；访问级别：internal；所属类型：PanelModel。
功能与设计目的：更新设备展示模式并通知设置持久化。
输入参数：Bool classic。
返回值与错误：Void。
实现流程：赋 classicDeviceView；调用 onDevicePresentationChanged。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：Published 状态变更并可能写入 AppSettings。
并发及生命周期：主线程视图状态更新。
边界条件：DeviceEntityView 只在非预览/模式强调时采用 classic。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-startcapture-method-sig1"></a>
### <code>PanelModel.startCapture()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.startCapture()#method#func startCapture()
完整签名：func startCapture()；起止行：187–187；访问级别：internal；所属类型：PanelModel。
功能与设计目的：以端口 1 为默认发起采集。
输入参数：无。
返回值与错误：Void。
实现流程：调用 onStartCapture?(1)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：请求开始单口采集。
并发及生命周期：同步发起，DeviceSession 操作异步。
边界条件：此便利入口固定传 1。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-stopcapture-method-sig1"></a>
### <code>PanelModel.stopCapture()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.stopCapture()#method#func stopCapture()
完整签名：func stopCapture()；起止行：188–188；访问级别：internal；所属类型：PanelModel。
功能与设计目的：转发结束采集请求。
输入参数：无。
返回值与错误：Void。
实现流程：调用 onStopCapture。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：请求停止采集并结束归档。
并发及生命周期：同步回调；设备停止异步执行。
边界条件：回调 nil 时无操作。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-history-getter-sig1"></a>
### <code>PanelModel.history</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.history#getter#private var history: PowerHistory { get }
完整签名：private var history: PowerHistory { get }；起止行：189–189；访问级别：private；所属类型：PanelModel。
功能与设计目的：选择当前图表数据源。
输入参数：isolatedHistory、device.history。
返回值与错误：PowerHistory；无显式错误。
实现流程：优先 isolatedHistory；否则活动 device.history；都无时构造空 history。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：可能构造临时空历史值；不改模型。
并发及生命周期：同步读取；历史快照按值传递。
边界条件：隔离演示历史优先于设备历史。
算法及性能：O(1) 选择；空历史构造成本未量测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-chartprojection-method-sig1"></a>
### <code>PanelModel.chartProjection()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.chartProjection()#method#func chartProjection() -> PowerChartProjection
完整签名：func chartProjection() -> PowerChartProjection；起止行：190–193；访问级别：internal；所属类型：PanelModel。
功能与设计目的：获取当前时间范围对应的曲线读数并利用缓存。
输入参数：当前 history、device.profile.id、chartSeconds。
返回值与错误：PowerChartProjection。
实现流程：调用 chartProjectionCache.projection(for:deviceID:seconds:)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：缓存命中时复用；未命中时更新缓存。
并发及生命周期：由 SwiftUI 构造图表时同步调用。
边界条件：history 由 history getter 选择；seconds 来自用户配置。
算法及性能：缓存 miss 时转换成本随历史点数和端口数增长；耗时未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-clearchartprojection-method-sig1"></a>
### <code>PanelModel.clearChartProjection()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.clearChartProjection()#method#func clearChartProjection()
完整签名：func clearChartProjection()；起止行：194–194；访问级别：internal；所属类型：PanelModel。
功能与设计目的：清空图表转换缓存。
输入参数：无。
返回值与错误：Void。
实现流程：chartProjectionCache.clear()。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：释放缓存投影引用。
并发及生命周期：SwiftUI 图表消失回调时同步调用。
边界条件：重复清除维持空缓存。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-spanlabel-method-sig1"></a>
### <code>PanelModel.spanLabel(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.spanLabel(_:)#method#static func spanLabel(_ seconds: Int) -> String
完整签名：static func spanLabel(_ seconds: Int) -> String；起止行：196–196；访问级别：internal；所属类型：PanelModel。
功能与设计目的：将图表时长秒数转为“分钟”标签。
输入参数：seconds。
返回值与错误：String。
实现流程：整数除以 60 并插入文案。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:)#method#private func chartSection(compact: Bool) -> some View</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: compact ? 8 : 16)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack#closure#closure()#callsite#HStack</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0#closure#closure()#callsite#Picker("时间范围", selection: Binding(get: { model.chartSeconds }, set: { model.setChartSeconds($0) })) {</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16.closure@hstack.closure@picker-selection-binding-get-model-chartseconds-set-model-setchartseconds-0.closure@foreach-panelmodel-spanchoices-id-self#closure#closure($0)#callsite#ForEach(PanelModel.spanChoices, id: \.self)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：纯同步函数。
边界条件：输入按分钟预设。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelmodel-captureheadline-getter-sig1"></a>
### <code>PanelModel.captureHeadline</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.captureHeadline#getter#var captureHeadline: String? { get }
完整签名：var captureHeadline: String? { get }；起止行：197–200；访问级别：internal；所属类型：PanelModel。
功能与设计目的：生成活动采集的持续时间与累计 Wh 摘要。
输入参数：captureStats、captureStartedAt、当前 Date。
返回值与错误：String?；stats/start 任一缺失时 nil。
实现流程：计算 Date().timeIntervalSince(start)；调用 CaptureResult.duration；格式化 energyWh。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.duration(_:)#method#public static func duration(_ seconds: Double) -> String</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：读取当前墙钟；每次视图求值可更新秒数。
边界条件：缺统计或开始时间时 nil。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-deviceselectionmenu-body-getter-sig1"></a>
### <code>DeviceSelectionMenu.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body#getter#var body: some View { get }
完整签名：var body: some View { get }；起止行：206–230；访问级别：internal；所属类型：DeviceSelectionMenu。
功能与设计目的：列出可选设备与配对/改名/启停/遗忘动作。
输入参数：model.devices、model.device。
返回值与错误：some View。
实现流程：Menu 中 ForEach devices；已选设备存在时添加设备维护项；始终提供添加设备；label 显示当前短名。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@label#closure#closure()#callsite#} label:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#DeviceSelectionMenu.body.closure@menu#closure#closure()#callsite#Menu</code>；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：用户动作触发设备管理回调。
并发及生命周期：SwiftUI 菜单交互。
边界条件：无配对设备时省略现有设备动作。
算法及性能：O(devices.count)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-theme-color-method-sig1"></a>
### <code>Theme.color(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#Theme.color(_:)#method#static func color(_ value: RGB) -> Color
完整签名：static func color(_ value: RGB) -> Color；起止行：249–249；访问级别：internal；所属类型：Theme。
功能与设计目的：把 RGB 值转为 SwiftUI Color。
输入参数：RGB。
返回值与错误：Color。
实现流程：Color(red:green:blue:)。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.powerReadout#getter#private var powerReadout: some View { get }</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.powerReadout.closure@hstack-alignment-firsttextbaseline-spacing-7#closure#closure()#callsite#HStack(alignment: .firstTextBaseline, spacing: 7)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：纯函数。
边界条件：RGB 分量由调用者提供。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-snap-getter-sig1"></a>
### <code>PanelView.snap</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.snap#getter#private var snap: DeviceSnapshot { get }
完整签名：private var snap: DeviceSnapshot { get }；起止行：270–270；访问级别：private；所属类型：PanelView。
功能与设计目的：缩短当前 model.snapshot 的视图读取。
输入参数：model。
返回值与错误：DeviceSnapshot。
实现流程：返回 model.snapshot。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：ObservableObject 更新时重算。
边界条件：无。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-paired-getter-sig1"></a>
### <code>PanelView.paired</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.paired#getter#private var paired: Bool { get }
完整签名：private var paired: Bool { get }；起止行：271–271；访问级别：private；所属类型：PanelView。
功能与设计目的：判断是否已有设备地址。
输入参数：model.deviceAddress。
返回值与错误：非空时 true。
实现流程：检查字符串是否为空。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步读取。
边界条件：空字符串表示未配对。
算法及性能：O(address 长度)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-selectingmode-getter-sig1"></a>
### <code>PanelView.selectingMode</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.selectingMode#getter#private var selectingMode: Bool { get }
完整签名：private var selectingMode: Bool { get }；起止行：272–272；访问级别：private；所属类型：PanelView。
功能与设计目的：判断当前呈现是否为模式选择。
输入参数：presentation。
返回值与错误：presentation == mode。
实现流程：枚举相等比较。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步读 ViewState。
边界条件：presentation 三态枚举。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-selectingpreview-getter-sig1"></a>
### <code>PanelView.selectingPreview</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.selectingPreview#getter#private var selectingPreview: Bool { get }
完整签名：private var selectingPreview: Bool { get }；起止行：273–273；访问级别：private；所属类型：PanelView。
功能与设计目的：判断当前呈现是否为设备预览。
输入参数：presentation。
返回值与错误：presentation == preview。
实现流程：枚举相等比较。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步。
边界条件：三态枚举。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-powerreadout-getter-sig1"></a>
### <code>PanelView.powerReadout</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.powerReadout#getter#private var powerReadout: some View { get }
完整签名：private var powerReadout: some View { get }；起止行：275–288；访问级别：private；所属类型：PanelView。
功能与设计目的：显示实时总输出数值和颜色等级。
输入参数：snap.connected、totalWatts、totalColor。
返回值与错误：some View。
实现流程：未连接显示破折号；连接时 WattStyle.format；Theme.color(totalColor)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#WattStyle.format(_:)#method#public static func format(_ w: Double) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.powerReadout.closure@hstack-alignment-firsttextbaseline-spacing-7#closure#closure()#callsite#HStack(alignment: .firstTextBaseline, spacing: 7)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#Theme.color(_:)#method#static func color(_ value: RGB) -> Color</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：视图状态变化重算。
边界条件：断连不显示旧总功率。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-body-getter-sig1"></a>
### <code>PanelView.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.body#getter#var body: some View { get }
完整签名：var body: some View { get }；起止行：290–296；访问级别：internal；所属类型：PanelView。
功能与设计目的：根据固定宽度配置选择菜单栏紧凑面板或独立窗口面板。
输入参数：fixedCompactWidth、compact。
返回值与错误：some View。
实现流程：fixedCompactWidth 时 compactPanel 固定 378，否则 dashboardPanel；统一 tint/font。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.body.closure@group#closure#closure()#callsite#Group</code>；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：无直接状态写入。
并发及生命周期：SwiftUI View 求值。
边界条件：compact 默认 true；DashboardView 显式传 false 固定宽度标记。
算法及性能：O(1) 分支。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-compactpanel-getter-sig1"></a>
### <code>PanelView.compactPanel</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel#getter#private var compactPanel: some View { get }
完整签名：private var compactPanel: some View { get }；起止行：298–326；访问级别：private；所属类型：PanelView。
功能与设计目的：构造 378px 菜单栏面板，呈现设备、总功率、四口列表、短曲线和快捷动作。
输入参数：snap、model 状态。
返回值与错误：some View。
实现流程：header；总功率；连接提示；四个 PortMonitorRow；合并提示；compact chart/capture banner；feedback/error；compactActions。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.captureBanner(compact:)#method#private func captureBanner(compact: Bool) -> some View</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:)#method#private func chartSection(compact: Bool) -> some View</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:)#method#private func connectionBanner(compact: Bool) -> some View</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：展开行、筛选和按钮状态写 ViewState/model。
并发及生命周期：弹出面板 SwiftUI 内容。
边界条件：compact 布局高度依内容滚动环境。
算法及性能：O(端口数)；图表高度 90。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-dashboardpanel-getter-sig1"></a>
### <code>PanelView.dashboardPanel</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel#getter#private var dashboardPanel: some View { get }
完整签名：private var dashboardPanel: some View { get }；起止行：328–354；访问级别：private；所属类型：PanelView。
功能与设计目的：构造独立监测窗口内滚动的实体/模式/曲线/采集内容。
输入参数：model、discovery、compact/availableWidth、selection state。
返回值与错误：some View。
实现流程：dashboardHeader；ScrollView 中按连接状态显示 banner、entitySection；模式页显示 cards，非预览页显示 chart，非预览页显示 capture；feedback/error；selectedPort 改变时关闭 showAllPorts。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.captureBanner(compact:)#method#private func captureBanner(compact: Bool) -> some View</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:)#method#private func chartSection(compact: Bool) -> some View</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:)#method#private func connectionBanner(compact: Bool) -> some View</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel.closure@onchange-of-selectedport#closure#closure()#callsite#.onChange(of: selectedPort)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：onChange 写 showAllPorts；子控件可提交设备命令。
并发及生命周期：独立窗口滚动视图生命周期。
边界条件：preview 隐藏 chart/capture；mode 显示 ModeSelectionCards。
算法及性能：O(1) 页面分支及 O(端口数) 子区。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-dashboardheader-getter-sig1"></a>
### <code>PanelView.dashboardHeader</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardHeader#getter#private var dashboardHeader: some View { get }
完整签名：private var dashboardHeader: some View { get }；起止行：356–372；访问级别：private；所属类型：PanelView。
功能与设计目的：显示当前页面标题、连接徽标、模式入口和预览入口。
输入参数：presentation、compact、snap、model.device。
返回值与错误：some View。
实现流程：标题按 mode/preview/device/monitor 选择；非 compact 显示连接标记；右侧固定两个入口；禁用 transition animation。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12#closure#closure()#callsite#HStack(alignment: .center, spacing: 12)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardHeader.closure@transaction#closure#closure($0)#callsite#.transaction</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：按钮子项改变 presentation。
并发及生命周期：SwiftUI 构建。
边界条件：header 234 宽度用于双按钮区域。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-sceneaction-getter-sig1"></a>
### <code>PanelView.sceneAction</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction#getter#private var sceneAction: some View { get }
完整签名：private var sceneAction: some View { get }；起止行：374–393；访问级别：private；所属类型：PanelView。
功能与设计目的：切换设备预览与监测页面。
输入参数：selectingPreview。
返回值与错误：some View。
实现流程：按钮在预览时返回 monitor，否则切 preview；图标/文案匹配当前模式。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.changeScene(to:)#method#private func changeScene(to next: DashboardPresentation)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction.closure@button#closure#closure()#callsite#Button</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction.closure@label#closure#closure()#callsite#} label:</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：改变 presentation。
并发及生命周期：用户点击回调。
边界条件：不影响设备状态。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-entitysection-getter-sig1"></a>
### <code>PanelView.entitySection</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.entitySection#getter#private var entitySection: some View { get }
完整签名：private var entitySection: some View { get }；起止行：395–413；访问级别：private；所属类型：PanelView。
功能与设计目的：按 compact/mode/preview 改变实体和详情布局。
输入参数：availableWidth、compact、selectingMode、selectingPreview、selectedPort。
返回值与错误：some View。
实现流程：普通宽屏选 HStack，紧凑/模式/预览选 VStack；构建 DeviceEntityView；非模式/预览显示 PortInspectorView。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.entitySection.closure@return-vstack-spacing-5#closure#closure()#callsite#return VStack(spacing: 5)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：端口选择 Binding 传递。
并发及生命周期：SwiftUI 布局重算。
边界条件：modeEmphasis/preview 控制实体宽高。
算法及性能：O(端口数) 子视图。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-selectedportdetails-getter-sig1"></a>
### <code>PanelView.selectedPortDetails</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.selectedPortDetails#getter#private var selectedPortDetails: some View { get }
完整签名：private var selectedPortDetails: some View { get }；起止行：415–420；访问级别：private；所属类型：PanelView。
功能与设计目的：显示当前选中端口详情。
输入参数：model、selectedPort。
返回值与错误：some View。
实现流程：创建 PortInspectorView；按 selectedPort 设置 identity、transition、animation。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：仅依赖 selectedPort/model。
并发及生命周期：选择变化时重建 identity。
边界条件：selectedPort 由 PanelView 初始值 1。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-chartsection-compact-method-sig1"></a>
### <code>PanelView.chartSection(compact:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:)#method#private func chartSection(compact: Bool) -> some View
完整签名：private func chartSection(compact: Bool) -> some View；起止行：423–438；访问级别：private；所属类型：PanelView。
功能与设计目的：绘制输出趋势标题、时长选择和 PowerChartView。
输入参数：compact。
返回值与错误：some View。
实现流程：Picker Binding 读 chartSeconds/调用 setChartSeconds；创建 PowerChartView；根据端口选择/compact 确定 focusedPort；回调更新 selectedPort/showAllPorts；按 compact 设 90 高度。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel#getter#private var compactPanel: some View { get }</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel#getter#private var dashboardPanel: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.spanLabel(_:)#method#static func spanLabel(_ seconds: Int) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: compact ? 8 : 16)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：改模型 chartSeconds、ViewState 端口显示。
并发及生命周期：SwiftUI 构建和交互回调。
边界条件：compact 或 showAllPorts 时 focusedPort nil。
算法及性能：O(1) 配置；绘图成本见 PowerChartView。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-modeentry-getter-sig1"></a>
### <code>PanelView.modeEntry</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry#getter#private var modeEntry: some View { get }
完整签名：private var modeEntry: some View { get }；起止行：440–458；访问级别：private；所属类型：PanelView。
功能与设计目的：进入充电模式选择或返回监测。
输入参数：selectingMode、snap.connected/sceneMode。
返回值与错误：some View。
实现流程：点击调用 changeScene(mode/monitor)；未处于模式时显示当前模式名或“充电模式”。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.name(_:)#method#public static func name(_ value: Int) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.changeScene(to:)#method#private func changeScene(to next: DashboardPresentation)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label#closure#closure()#callsite#Button { changeScene(to: selectingMode ? .monitor : .mode) } label:</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：改 presentation。
并发及生命周期：用户点击回调。
边界条件：断连显示通用入口文案。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-changescene-to-method-sig1"></a>
### <code>PanelView.changeScene(to:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.changeScene(to:)#method#private func changeScene(to next: DashboardPresentation)
完整签名：private func changeScene(to next: DashboardPresentation)；起止行：460–464；访问级别：private；所属类型：PanelView。
功能与设计目的：带系统减动偏好动画切换 presentation。
输入参数：目标 DashboardPresentation。
返回值与错误：Void。
实现流程：withAnimation(reduceMotion ? nil : DashboardPresentation.animation) 写 presentation。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry.closure@button#closure#closure()#callsite#Button</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry#getter#private var modeEntry: some View { get }</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.sceneAction#getter#private var sceneAction: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.changeScene(to:).closure@withanimation-reducemotion-nil-dashboardpresentation-animation#closure#closure()#callsite#withAnimation(reduceMotion ? nil : DashboardPresentation.animation)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：更新 ViewState presentation。
并发及生命周期：同步 UI action。
边界条件：reduceMotion 时不加动画。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-connectionbanner-compact-method-sig1"></a>
### <code>PanelView.connectionBanner(compact:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:)#method#private func connectionBanner(compact: Bool) -> some View
完整签名：private func connectionBanner(compact: Bool) -> some View；起止行：467–497；访问级别：private；所属类型：PanelView。
功能与设计目的：未连接时给出设备状态、发现提示和启用/配对/重连动作。
输入参数：compact。
返回值与错误：some View。
实现流程：按 snap.error、paired、discovery.scanError/scanning/nearby 选 message；按设备 enabled 与 compact 选择动作按钮；宽屏加卡片背景边框。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel#getter#private var compactPanel: some View { get }</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel#getter#private var dashboardPanel: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@background#closure#closure()#callsite#.background</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.connectionBanner(compact:).closure@overlay#closure#closure()#callsite#.overlay</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：按钮触发配对/重连/启用回调。
并发及生命周期：SwiftUI 构建与用户事件。
边界条件：已停用设备显示启用按钮；paired 决定配对/重连文案。
算法及性能：O(附近设备数) 查找 Cuktech charger。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-capturebanner-compact-method-sig1"></a>
### <code>PanelView.captureBanner(compact:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.captureBanner(compact:)#method#private func captureBanner(compact: Bool) -> some View
完整签名：private func captureBanner(compact: Bool) -> some View；起止行：500–510；访问级别：private；所属类型：PanelView。
功能与设计目的：采集活动时显示时间和 Wh 摘要。
输入参数：compact。
返回值与错误：有 captureHeadline 时 some View，否则不生成内容。
实现流程：读取 model.captureHeadline；构造红色 record 标签和卡片 padding。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactPanel#getter#private var compactPanel: some View { get }</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.dashboardPanel#getter#private var dashboardPanel: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.captureBanner(compact:).closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：只读模型。
并发及生命周期：SwiftUI 重算。
边界条件：captureHeadline nil 时隐藏。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelview-compactactions-getter-sig1"></a>
### <code>PanelView.compactActions</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions#getter#private var compactActions: some View { get }
完整签名：private var compactActions: some View { get }；起止行：512–534；访问级别：private；所属类型：PanelView。
功能与设计目的：提供读取间隔、关于、固定、设置和独立窗口入口。
输入参数：model.pollInterval、pinned。
返回值与错误：some View。
实现流程：GlassEffectContainer 中 Menu/Picker；固定按钮调 togglePin；设置/窗口按钮调回调。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.compactActions.closure@glasseffectcontainer-spacing-8#closure#closure()#callsite#GlassEffectContainer(spacing: 8)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：写 pollInterval/pinned 或打开窗口/设置。
并发及生命周期：用户 action。
边界条件：读取间隔选项固定为 1/2/3/5/10 秒。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelcontroller-init-initializer-sig1"></a>
### <code>PanelController.init()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.init()#initializer#override init()
完整签名：override init()；起止行：543–548；访问级别：internal；所属类型：PanelController。
功能与设计目的：初始化 PanelModel，并关联固定回调以改变 popover behavior。
输入参数：无。
返回值与错误：PanelController。
实现流程：super.init；设 model.onPinChanged 闭包；按 pinned 调 popover.behavior。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.init().closure@model-onpinchanged#closure#closure(pinned)#callsite#model.onPinChanged =</code>；框架动态调用：AppKit/MetalKit 覆写回调；父类或系统事件动态派发。
状态与副作用：建立 model 与 controller 的弱引用回调。
并发及生命周期：对象初始化；闭包弱捕获 self。
边界条件：popover 尚未创建时可选链无操作。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelcontroller-toggle-relativeto-method-sig1"></a>
### <code>PanelController.toggle(relativeTo:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.toggle(relativeTo:)#method#func toggle(relativeTo button: NSStatusBarButton?)
完整签名：func toggle(relativeTo button: NSStatusBarButton?)；起止行：549–551；访问级别：internal；所属类型：PanelController。
功能与设计目的：切换弹出面板开/关。
输入参数：可选 NSStatusBarButton。
返回值与错误：Void。
实现流程：已显示则 close，否则 show(relativeTo:)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.close()#method#func close()</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.show(relativeTo:)#method#func show(relativeTo button: NSStatusBarButton?)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：操作 NSPopover 显示状态。
并发及生命周期：AppKit UI action。
边界条件：button nil 时 show 不创建窗口。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelcontroller-show-relativeto-method-sig1"></a>
### <code>PanelController.show(relativeTo:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.show(relativeTo:)#method#func show(relativeTo button: NSStatusBarButton?)
完整签名：func show(relativeTo button: NSStatusBarButton?)；起止行：552–564；访问级别：internal；所属类型：PanelController。
功能与设计目的：延迟创建并呈现菜单栏 NSPopover。
输入参数：可选状态栏按钮。
返回值与错误：Void；button nil 时直接返回。
实现流程：保存 button；popover nil 时创建并设 delegate/NSHostingController root PanelView；按 pinned 设 behavior；相对按钮弹出；设置窗口 level。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.toggle(relativeTo:)#method#func toggle(relativeTo button: NSStatusBarButton?)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：创建/显示 popover 与 SwiftUI host window；设置 floating/normal。
并发及生命周期：主线程 AppKit UI。
边界条件：popover 只创建一次并复用。
算法及性能：首次 O(1) 创建；视图构建成本由子树决定。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelcontroller-close-method-sig1"></a>
### <code>PanelController.close()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.close()#method#func close()
完整签名：func close()；起止行：565–565；访问级别：internal；所属类型：PanelController。
功能与设计目的：请求 popover 关闭。
输入参数：无。
返回值与错误：Void。
实现流程：popover?.performClose(nil)。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.toggle(relativeTo:)#method#func toggle(relativeTo button: NSStatusBarButton?)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：关闭菜单栏弹出面板。
并发及生命周期：主线程 UI。
边界条件：popover nil 时无操作。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-panelview-panelcontroller-setalwaysontop-method-sig1"></a>
### <code>PanelController.setAlwaysOnTop(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.setAlwaysOnTop(_:)#method#func setAlwaysOnTop(_ value: Bool)
完整签名：func setAlwaysOnTop(_ value: Bool)；起止行：566–569；访问级别：internal；所属类型：PanelController。
功能与设计目的：修改 PanelModel 标志及 popover host window level。
输入参数：Bool。
返回值与错误：Void。
实现流程：写 model.alwaysOnTop；窗口存在时设 floating/normal。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：更新 model 和 host window 层级。
并发及生命周期：主线程 UI。
边界条件：contentViewController/window 尚不存在时只更新 model。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

