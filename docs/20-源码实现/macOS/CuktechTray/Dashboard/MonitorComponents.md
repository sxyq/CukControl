# MonitorComponents.swift 实现说明

源码：src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift
源码版本：5ce95d67116dd8ab943c62da124c6caaa9387a89。端口展示均消费 DeviceSnapshot；开关只提交 PanelModel.setPort 请求。

## 普通实现体

<a id="sym-monitorcomponents-connectionbadge-body-getter-sig1"></a>
### <code>ConnectionBadge.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#ConnectionBadge.body#getter#var body: some View { get }
完整签名：var body: some View { get }；起止行：7–16；访问级别：internal；所属类型：ConnectionBadge。
功能与设计目的：以胶囊标签呈现连接/断开状态。
输入参数：connected。
返回值与错误：some View。
实现流程：按 connected 选文案、SF Symbol、颜色和无障碍标签。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：无，仅读属性。
并发及生命周期：SwiftUI 值变化重算。
边界条件：Bool 两态。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-snapshot-getter-sig1"></a>
### <code>PortInspectorView.snapshot</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.snapshot#getter#private var snapshot: DeviceSnapshot { get }
完整签名：private var snapshot: DeviceSnapshot { get }；起止行：23–23；访问级别：private；所属类型：PortInspectorView。
功能与设计目的：从 PanelModel 读取当前快照。
输入参数：model。
返回值与错误：DeviceSnapshot。
实现流程：返回 model.snapshot。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：只读。
并发及生命周期：SwiftUI @ObservedObject 更新时重算。
边界条件：snapshot 永远有默认实例。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-port-getter-sig1"></a>
### <code>PortInspectorView.port</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.port#getter#private var port: PortSlot { get }
完整签名：private var port: PortSlot { get }；起止行：24–24；访问级别：private；所属类型：PortInspectorView。
功能与设计目的：取当前 portIndex 对应端口。
输入参数：snapshot、portIndex。
返回值与错误：PortSlot；未找到时强制解包失败。
实现流程：在 snapshot.ports.first(where:) 匹配 index。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步快照读取。
边界条件：调用方须给出存在端口索引；PanelView 初值为 1，实体选取范围为 1...4。
算法及性能：O(p)，当前四口。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-readingport-getter-sig1"></a>
### <code>PortInspectorView.readingPort</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.readingPort#getter#private var readingPort: PortSlot { get }
完整签名：private var readingPort: PortSlot { get }；起止行：25–27；访问级别：private；所属类型：PortInspectorView。
功能与设计目的：合并模式下为乘客端口读取 owner 的读数。
输入参数：snapshot、portIndex、port。
返回值与错误：PortSlot；owner 查找未命中时强制解包失败。
实现流程：pairMerged 且 portIndex≥3 时查 mergedOwner，否则返回 port。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.readingPort.closure@snapshot-pairmerged-portindex-3-snapshot-ports-first#closure#closure($0)#callsite#snapshot.pairMerged && portIndex >= 3 ? snapshot.ports.first</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步快照读取。
边界条件：合并 C3+A 仅对 index 3/4 切 owner。
算法及性能：O(p)，当前四口。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-color-getter-sig1"></a>
### <code>PortInspectorView.color</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.color#getter#private var color: Color { get }
完整签名：private var color: Color { get }；起止行：28–28；访问级别：private；所属类型：PortInspectorView。
功能与设计目的：以实际读数通道的索引选择颜色。
输入参数：readingPort。
返回值与错误：Theme.portColors[readingPort.index-1]。
实现流程：索引颜色数组。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步。
边界条件：端口索引需为合法 1...4。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-merged-getter-sig1"></a>
### <code>PortInspectorView.merged</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.merged#getter#private var merged: Bool { get }
完整签名：private var merged: Bool { get }；起止行：29–29；访问级别：private；所属类型：PortInspectorView。
功能与设计目的：判定当前显示端口是否为合并乘客。
输入参数：snapshot、port。
返回值与错误：Bool。
实现流程：调用 snapshot.isMergedPassenger(port)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步。
边界条件：owner 不视为 passenger。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-readable-getter-sig1"></a>
### <code>PortInspectorView.readable</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.readable#getter#private var readable: Bool { get }
完整签名：private var readable: Bool { get }；起止行：30–30；访问级别：private；所属类型：PortInspectorView。
功能与设计目的：确定读数区域是否使用实际数值。
输入参数：snapshot、readingPort。
返回值与错误：connected 且 hasData 时 true。
实现流程：逻辑与判断。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步。
边界条件：不额外要求 port.enabled；显示 owner 读数时由 readingPort 决定。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-status-getter-sig1"></a>
### <code>PortInspectorView.status</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.status#getter#private var status: String { get }
完整签名：private var status: String { get }；起止行：31–37；访问级别：private；所属类型：PortInspectorView。
功能与设计目的：生成端口连接、读数、合并、供电与空载状态文案。
输入参数：snapshot、readingPort、port、portIndex。
返回值与错误：String。
实现流程：断连返回 snapshot.status；无读数显示等待；合并乘客显示 C3+A 共用通道及空载/输出；disabled 显示输出关闭；否则显示空载/输出。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步。
边界条件：合并乘客状态先于 enabled 判断。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-body-getter-sig1"></a>
### <code>PortInspectorView.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body#getter#var body: some View { get }
完整签名：var body: some View { get }；起止行：39–93；访问级别：internal；所属类型：PortInspectorView。
功能与设计目的：显示单端口状态、功率、电压/电流、供电开关及采样时间。
输入参数：model、portIndex、reduceMotion。
返回值与错误：some View。
实现流程：取当前端口和 owner；画标题/状态/读数/指标；可读且非乘客时显示 Toggle；连接时显示时间；合并端口显示口径提示；按 watts 动画。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10#closure#closure()#callsite#VStack(alignment: .leading, spacing: 10)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.metric(_:value:unit:)#method#private func metric(_ title: String, value: Double, unit: String) -> some View</code>；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：Toggle 写入 setPort 请求；不直接更新设备 snapshot。
并发及生命周期：SwiftUI @ObservedObject 状态更新；设备确认通过后续快照体现。
边界条件：乘客端口不显示供电 Toggle；断连不显示采样时间。
算法及性能：O(1)，少量 Text/Stack。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-metric-value-unit-method-sig1"></a>
### <code>PortInspectorView.metric(_:value:unit:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.metric(_:value:unit:)#method#private func metric(_ title: String, value: Double, unit: String) -> some View
完整签名：private func metric(_ title: String, value: Double, unit: String) -> some View；起止行：95–102；访问级别：private；所属类型：PortInspectorView。
功能与设计目的：生成电压/电流指标标签与数值。
输入参数：标题、Double 值、单位。
返回值与错误：some View；readable 时格式化三位小数，否则破折号。
实现流程：构造 VStack；数字等宽；按 readable 决定显示。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.metric(_:value:unit:).closure@vstack-alignment-leading-spacing-2#closure#closure()#callsite#VStack(alignment: .leading, spacing: 2)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：SwiftUI 子视图构建。
边界条件：readable 基于设备连接与 owner hasData。
算法及性能：O(1) 格式化。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-snapshot-getter-sig1"></a>
### <code>PortMonitorRow.snapshot</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.snapshot#getter#private var snapshot: DeviceSnapshot { get }
完整签名：private var snapshot: DeviceSnapshot { get }；起止行：112–112；访问级别：private；所属类型：PortMonitorRow。
功能与设计目的：读取当前 PanelModel.snapshot。
输入参数：model。
返回值与错误：DeviceSnapshot。
实现流程：返回 model.snapshot。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：@ObservedObject 更新时 SwiftUI 重算。
边界条件：默认 snapshot 可表示未连接状态。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-merged-getter-sig1"></a>
### <code>PortMonitorRow.merged</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.merged#getter#private var merged: Bool { get }
完整签名：private var merged: Bool { get }；起止行：113–113；访问级别：private；所属类型：PortMonitorRow。
功能与设计目的：判定当前端口是否是合并乘客。
输入参数：snapshot、port。
返回值与错误：Bool。
实现流程：调用 snapshot.isMergedPassenger(port)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步。
边界条件：合并 owner 不隐藏开关。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-title-getter-sig1"></a>
### <code>PortMonitorRow.title</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.title#getter#private var title: String { get }
完整签名：private var title: String { get }；起止行：114–114；访问级别：private；所属类型：PortMonitorRow。
功能与设计目的：读取 snapshot 的端口显示名称。
输入参数：snapshot、port。
返回值与错误：String。
实现流程：snapshot.rowName(port)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步。
边界条件：合并 owner 名称由快照提供。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-color-getter-sig1"></a>
### <code>PortMonitorRow.color</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.color#getter#private var color: Color { get }
完整签名：private var color: Color { get }；起止行：115–115；访问级别：private；所属类型：PortMonitorRow。
功能与设计目的：按端口索引从 Theme.portColors 取颜色。
输入参数：port.index。
返回值与错误：Color。
实现流程：取 (index−1) 对颜色数量取余的项。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步。
边界条件：索引应为正；模运算循环使用调色数组。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-body-getter-sig1"></a>
### <code>PortMonitorRow.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body#getter#var body: some View { get }
完整签名：var body: some View { get }；起止行：117–172；访问级别：internal；所属类型：PortMonitorRow。
功能与设计目的：呈现单口摘要、供电开关、详情展开控件和可选详情。
输入参数：model、port、expanded、compact、onExpand。
返回值与错误：some View。
实现流程：构建端口名称/状态/详情/瓦数；非 merged 显示 Toggle；详情按钮调 onExpand；expanded 时显示电压、电流、功率；按 compact 改尺寸与背景。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@overlay#closure#closure()#callsite#.overlay</code>; <code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)</code>；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：开关发起 setPort；按钮执行父 onExpand；无直接设备状态写入。
并发及生命周期：SwiftUI Published 状态更新。
边界条件：断连、缺读、busy 禁用 Toggle；合并 passenger 隐藏 Toggle。
算法及性能：O(1) 单行；展开时额外 3 个指标。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-statuslabel-getter-sig1"></a>
### <code>PortMonitorRow.statusLabel</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.statusLabel#getter#private var statusLabel: some View { get }
完整签名：private var statusLabel: some View { get }；起止行：174–181；访问级别：private；所属类型：PortMonitorRow。
功能与设计目的：将连接、合并、关闭、缺读、空载、输出状态变成徽标。
输入参数：snapshot、merged、port。
返回值与错误：Text view。
实现流程：按状态顺序求 text/tint；构造 Capsule 标签。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步 view getter。
边界条件：合并 passenger 优先于端口关闭/缺读文字。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-expandeddetails-getter-sig1"></a>
### <code>PortMonitorRow.expandedDetails</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.expandedDetails#getter#private var expandedDetails: some View { get }
完整签名：private var expandedDetails: some View { get }；起止行：183–194；访问级别：private；所属类型：PortMonitorRow。
功能与设计目的：展开显示电压、电流、功率三项。
输入参数：port、snapshot。
返回值与错误：some View。
实现流程：Divider；HStack 调 metric 三次；缺数据各显示破折号。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.expandedDetails.closure@vstack-alignment-leading-spacing-11#closure#closure()#callsite#VStack(alignment: .leading, spacing: 11)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.metric(_:_:)#method#private func metric(_ title: String, _ value: String) -> some View</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：hasData 决定读数/破折号；merged 状态不在此处额外改写值。
算法及性能：固定三项 O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-metric-method-sig1"></a>
### <code>PortMonitorRow.metric(_:_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.metric(_:_:)#method#private func metric(_ title: String, _ value: String) -> some View
完整签名：private func metric(_ title: String, _ value: String) -> some View；起止行：196–202；访问级别：private；所属类型：PortMonitorRow。
功能与设计目的：构造端口详情中的单项标签与值。
输入参数：标题及已格式化字符串。
返回值与错误：some View。
实现流程：VStack 两行 Text；value 等宽数字。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.expandedDetails#getter#private var expandedDetails: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.metric(_:_:).closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步构建子视图。
边界条件：格式化由调用者决定。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

## 闭包实现体

<a id="sym-monitorcomponents-portinspectorview-port-closure-private-var-port-portslot-snapshot-ports-first-closure-sig1"></a>
### <code>PortInspectorView.port.closure@private-var-port-portslot-snapshot-ports-first</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.port.closure@private-var-port-portslot-snapshot-ports-first#closure#closure($0)#callsite#private var port: PortSlot { snapshot.ports.first
完整签名：closure($0)；源码闭包类型：(_ item: PortSlot) -> Bool；起止行：24–24；访问级别：internal；所属类型/上下文：PortInspectorView。
功能与设计目的：查找 index 与 portIndex 匹配的槽位。
输入参数：PortSlot；捕获 portIndex。
返回值与错误：Bool。
实现流程：比较 item.index == portIndex。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：同步未逃逸。
边界条件：未命中后外层强制解包失败。
算法及性能：O(p)，当前四口。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-readingport-closure-snapshot-pairmerged-portindex-3-snapshot-ports-first-closure-sig1"></a>
### <code>PortInspectorView.readingPort.closure@snapshot-pairmerged-portindex-3-snapshot-ports-first</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.readingPort.closure@snapshot-pairmerged-portindex-3-snapshot-ports-first#closure#closure($0)#callsite#snapshot.pairMerged && portIndex >= 3 ? snapshot.ports.first
完整签名：closure($0)；源码闭包类型：(_ item: PortSlot) -> Bool；起止行：26–26；访问级别：private；所属类型/上下文：PortInspectorView.readingPort。
功能与设计目的：合并乘客端口读取 mergedOwner 对应槽位。
输入参数：PortSlot；捕获 snapshot.mergedOwner。
返回值与错误：Bool。
实现流程：比较 item.index 与 owner。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.readingPort#getter#private var readingPort: PortSlot { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：同步未逃逸。
边界条件：owner 必须存在于 ports；外层使用强制解包。
算法及性能：O(p)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-body-closure-vstack-alignment-leading-spacing-10-closure-sig1"></a>
### <code>PortInspectorView.body.closure@vstack-alignment-leading-spacing-10</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10#closure#closure()#callsite#VStack(alignment: .leading, spacing: 10)
完整签名：closure()；源码闭包类型：() -> some View；起止行：40–88；访问级别：internal；所属类型/上下文：PortInspectorView.body。
功能与设计目的：组合标题、主功率、指标、供电、时间及合并说明。
输入参数：无；捕获 snapshot/model/portIndex。
返回值与错误：some View。
实现流程：依序构建 Header、主读数、指标区、Toggle 或状态占位、时间和合并提示。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack#closure#closure()#callsite#HStack</code>; <code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack#closure#closure()#callsite#HStack#occurrence#2</code>; <code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18#closure#closure()#callsite#HStack(alignment: .bottom, spacing: 18)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：Toggle Binding 写设备请求。
并发及生命周期：SwiftUI 构建和事件回调。
边界条件：snapshot.connected 与 pairMerged 分别控制时间/说明。
算法及性能：固定结构。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-body-closure-vstack-alignment-leading-spacing-10-closure-hstack-closure-sig1"></a>
### <code>PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack#closure#closure()#callsite#HStack
完整签名：closure()；源码闭包类型：() -> some View；起止行：41–48；访问级别：internal；所属类型/上下文：PortInspectorView.body.closure@vstack-alignment-leading-spacing-10。
功能与设计目的：显示颜色标记、端口名称及 USB 类型。
输入参数：无；捕获 color/snapshot/portIndex。
返回值与错误：some View。
实现流程：左侧 HStack 标记和 rowName；Spacer；右侧按 portIndex 显示 USB-A/C。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10#closure#closure()#callsite#VStack(alignment: .leading, spacing: 10)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：端口 4 标 USB-A，其余 USB-C。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-body-closure-vstack-alignment-leading-spacing-10-closure-hstack-closure-hstack-spacing-8-closure-sig1"></a>
### <code>PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack.closure@hstack-spacing-8</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)
完整签名：closure()；源码闭包类型：() -> some View；起止行：42–45；访问级别：internal；所属类型/上下文：PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack。
功能与设计目的：组合端口色点与 rowName。
输入参数：无；捕获 color/snapshot/port。
返回值与错误：some View。
实现流程：Circle 填充 color；Text(snapshot.rowName(port))。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack#closure#closure()#callsite#HStack</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：无。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-body-closure-vstack-alignment-leading-spacing-10-closure-hstack-alignment-bottom-spacing-18-closure-sig1"></a>
### <code>PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18#closure#closure()#callsite#HStack(alignment: .bottom, spacing: 18)
完整签名：closure()；源码闭包类型：() -> some View；起止行：49–65；访问级别：internal；所属类型/上下文：PortInspectorView.body.closure@vstack-alignment-leading-spacing-10。
功能与设计目的：并排呈现状态/瓦数和电压/电流。
输入参数：无；捕获 status、readable、readingPort、color。
返回值与错误：some View。
实现流程：左列显示状态及数值；右列调用 metric 两次。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10#closure#closure()#callsite#VStack(alignment: .leading, spacing: 10)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18.closure@vstack-alignment-leading-spacing-7#closure#closure()#callsite#VStack(alignment: .leading, spacing: 7)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：readable false 时功率、电压、电流显示破折号。
算法及性能：固定两指标。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-body-closure-vstack-alignment-leading-spacing-10-closure-hstack-alignment-bottom-spacing-18-closure-vstack-alignment-leading-spacing-4-closure-sig1"></a>
### <code>PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18.closure@vstack-alignment-leading-spacing-4</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)
完整签名：closure()；源码闭包类型：() -> some View；起止行：50–59；访问级别：internal；所属类型/上下文：PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18。
功能与设计目的：展示状态及主要瓦数。
输入参数：无；捕获 status/readable/readingPort/color。
返回值与错误：some View。
实现流程：Text(status)；格式化功率到 3 位小数或破折号；附 W 单位。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18#closure#closure()#callsite#HStack(alignment: .bottom, spacing: 18)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18.closure@vstack-alignment-leading-spacing-4.closure@hstack-alignment-firsttextbaseline-spacing-7#closure#closure()#callsite#HStack(alignment: .firstTextBaseline, spacing: 7)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：读取缺失时不显示旧功率。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-body-closure-vstack-alignment-leading-spacing-10-closure-hstack-alignment-bottom-spacing-18-closure-vstack-alignment-leading-spacing-4-closure-hstack-alignment-firsttextbaseline-spacing-7-closure-sig1"></a>
### <code>PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18.closure@vstack-alignment-leading-spacing-4.closure@hstack-alignment-firsttextbaseline-spacing-7</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18.closure@vstack-alignment-leading-spacing-4.closure@hstack-alignment-firsttextbaseline-spacing-7#closure#closure()#callsite#HStack(alignment: .firstTextBaseline, spacing: 7)
完整签名：closure()；源码闭包类型：() -> some View；起止行：52–58；访问级别：internal；所属类型/上下文：PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18.closure@vstack-alignment-leading-spacing-4。
功能与设计目的：对齐功率数字和 W 单位。
输入参数：无；捕获 readable/readingPort/color。
返回值与错误：some View。
实现流程：readable 时格式化 readingPort.watts；否则破折号；附单位。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：nil/缺读不复用显示值。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-body-closure-vstack-alignment-leading-spacing-10-closure-hstack-alignment-bottom-spacing-18-closure-vstack-alignment-leading-spacing-7-closure-sig1"></a>
### <code>PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18.closure@vstack-alignment-leading-spacing-7</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18.closure@vstack-alignment-leading-spacing-7#closure#closure()#callsite#VStack(alignment: .leading, spacing: 7)
完整签名：closure()；源码闭包类型：() -> some View；起止行：61–64；访问级别：internal；所属类型/上下文：PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18。
功能与设计目的：纵向显示电压和电流两项。
输入参数：无；捕获 readingPort。
返回值与错误：some View。
实现流程：调用 metric("电压",...), metric("电流",...)。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack-alignment-bottom-spacing-18#closure#closure()#callsite#HStack(alignment: .bottom, spacing: 18)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：格式由 metric/readable 判断。
算法及性能：固定两项。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-body-closure-vstack-alignment-leading-spacing-10-closure-hstack-closure-sig2"></a>
### <code>PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack#closure#closure()#callsite#HStack#occurrence#2
完整签名：closure()；源码闭包类型：() -> some View；起止行：67–78；访问级别：internal；所属类型/上下文：PortInspectorView.body.closure@vstack-alignment-leading-spacing-10。
功能与设计目的：显示端口供电标签及开关或说明文本。
输入参数：无；捕获 readable、merged、port、model。
返回值与错误：some View。
实现流程：readable 且非 merged 时构造 Toggle；否则显示共用读数或破折号。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10#closure#closure()#callsite#VStack(alignment: .leading, spacing: 10)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack.closure@get#closure#closure()#callsite#get:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack.closure@get-port-enabled-set#closure#closure($0)#callsite#get: { port.enabled }, set:</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：Toggle 切换发出端口开关请求。
并发及生命周期：用户开关时执行 Binding setter。
边界条件：busy 禁用开关；合并乘客不显示开关。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-body-closure-vstack-alignment-leading-spacing-10-closure-hstack-closure-get-closure-sig1"></a>
### <code>PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack.closure@get</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack.closure@get#closure#closure()#callsite#get:
完整签名：closure()；源码闭包类型：() -> Bool；起止行：72–72；访问级别：internal；所属类型/上下文：PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack。
功能与设计目的：向 Toggle 提供端口 enabled 值。
输入参数：无；捕获 port。
返回值与错误：Bool。
实现流程：返回 port.enabled。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack#closure#closure()#callsite#HStack#occurrence#2</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：无。
并发及生命周期：控件读取绑定时同步调用。
边界条件：Toggle 仅在 readable 且非 merged 时创建。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-body-closure-vstack-alignment-leading-spacing-10-closure-hstack-closure-get-port-enabled-set-closure-sig1"></a>
### <code>PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack.closure@get-port-enabled-set</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack.closure@get-port-enabled-set#closure#closure($0)#callsite#get: { port.enabled }, set:
完整签名：closure($0)；源码闭包类型：(_ enabled: Bool) -> Void；起止行：72–72；访问级别：internal；所属类型/上下文：PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack。
功能与设计目的：将 Toggle 值提交给面板模型。
输入参数：enabled。
返回值与错误：Void。
实现流程：model.setPort(port.zeroBasedIndex, enabled)。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.body.closure@vstack-alignment-leading-spacing-10.closure@hstack#closure#closure()#callsite#HStack#occurrence#2</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：触发 TrayController 端口控制回调；UI 等设备快照回读。
并发及生命周期：主线程控件动作，设备命令由外层异步处理。
边界条件：绑定只在 readable/非 merged 条件下存在。
算法及性能：O(1) 请求。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portinspectorview-metric-value-unit-closure-vstack-alignment-leading-spacing-2-closure-sig1"></a>
### <code>PortInspectorView.metric(_:value:unit:).closure@vstack-alignment-leading-spacing-2</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.metric(_:value:unit:).closure@vstack-alignment-leading-spacing-2#closure#closure()#callsite#VStack(alignment: .leading, spacing: 2)
完整签名：closure()；源码闭包类型：() -> some View；起止行：96–101；访问级别：private；所属类型/上下文：PortInspectorView.metric(_:value:unit:)。
功能与设计目的：组合指标标题和格式化值。
输入参数：无；捕获 title/value/unit/readable。
返回值与错误：some View。
实现流程：标题次要色；readable 时格式化 value 与 unit，否则破折号。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortInspectorView.metric(_:value:unit:)#method#private func metric(_ title: String, value: Double, unit: String) -> some View</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：使用外层 readable 状态。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-body-closure-vstack-alignment-leading-spacing-0-closure-sig1"></a>
### <code>PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)
完整签名：closure()；源码闭包类型：() -> some View；起止行：118–164；访问级别：internal；所属类型/上下文：PortMonitorRow.body。
功能与设计目的：组合端口行、开关、展开按钮及可选详情。
输入参数：无；捕获 snapshot/port/expanded/compact。
返回值与错误：some View。
实现流程：构造 header HStack；expanded 时加入 expandedDetails；配置尺寸、背景与边框。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13#closure#closure()#callsite#HStack(spacing: 13)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：子 Toggle 提交 PanelModel.setPort；展开按钮调 onExpand。
并发及生命周期：SwiftUI 状态变化重算。
边界条件：compact 不画卡片边框，expanded 决定详情存在。
算法及性能：O(1) 结构。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-13-closure-sig1"></a>
### <code>PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13#closure#closure()#callsite#HStack(spacing: 13)
完整签名：closure()；源码闭包类型：() -> some View；起止行：119–154；访问级别：internal；所属类型/上下文：PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0。
功能与设计目的：绘制端口色条、名称/状态、详情和可选供电 Toggle。
输入参数：无；捕获 port/title/color/model。
返回值与错误：some View。
实现流程：左侧色条；名称和 statusLabel；detail；右侧瓦数；非 merged 时 toggle；展开 Button。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@button-action-onexpand#closure#closure()#callsite#Button(action: onExpand)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@get#closure#closure()#callsite#get:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@set#closure#closure($0)#callsite#set:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@vstack-alignment-leading-spacing-6#closure#closure()#callsite#VStack(alignment: .leading, spacing: 6)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：供电 setter 发控制请求，展开 action 调 onExpand。
并发及生命周期：用户事件回调。
边界条件：合并 passenger 隐藏 toggle。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-13-closure-vstack-alignment-leading-spacing-6-closure-sig1"></a>
### <code>PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@vstack-alignment-leading-spacing-6</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@vstack-alignment-leading-spacing-6#closure#closure()#callsite#VStack(alignment: .leading, spacing: 6)
完整签名：closure()；源码闭包类型：() -> some View；起止行：121–130；访问级别：internal；所属类型/上下文：PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13。
功能与设计目的：纵向组合端口标题/状态和详细电气数据。
输入参数：无；捕获 title/snapshot/port。
返回值与错误：some View。
实现流程：HStack 放标题与徽标；Text 展示 rowDetail 或等待连接。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13#closure#closure()#callsite#HStack(spacing: 13)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@vstack-alignment-leading-spacing-6.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：snapshot.connected 决定 detail 文案。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-13-closure-vstack-alignment-leading-spacing-6-closure-hstack-spacing-8-closure-sig1"></a>
### <code>PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@vstack-alignment-leading-spacing-6.closure@hstack-spacing-8</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@vstack-alignment-leading-spacing-6.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)
完整签名：closure()；源码闭包类型：() -> some View；起止行：122–125；访问级别：internal；所属类型/上下文：PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@vstack-alignment-leading-spacing-6。
功能与设计目的：并排显示端口名和状态徽标。
输入参数：无；捕获 title。
返回值与错误：some View。
实现流程：Text(title) 与 statusLabel。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@vstack-alignment-leading-spacing-6#closure#closure()#callsite#VStack(alignment: .leading, spacing: 6)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：compact 改字体。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-13-closure-get-closure-sig1"></a>
### <code>PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@get</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@get#closure#closure()#callsite#get:
完整签名：closure()；源码闭包类型：() -> Bool；起止行：137–137；访问级别：internal；所属类型/上下文：PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13。
功能与设计目的：读取端口供电开关值。
输入参数：无；捕获 port。
返回值与错误：port.enabled。
实现流程：直接返回属性。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13#closure#closure()#callsite#HStack(spacing: 13)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：无。
并发及生命周期：控件读取绑定时调用。
边界条件：toggle 对非连接/缺读/merged 条件禁用或不生成。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-13-closure-set-closure-sig1"></a>
### <code>PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@set</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@set#closure#closure($0)#callsite#set:
完整签名：closure($0)；源码闭包类型：(_ enabled: Bool) -> Void；起止行：138–138；访问级别：internal；所属类型/上下文：PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13。
功能与设计目的：提交端口供电切换请求。
输入参数：enabled。
返回值与错误：Void。
实现流程：model.setPort(port.zeroBasedIndex, enabled)。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13#closure#closure()#callsite#HStack(spacing: 13)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：设备控制回调由 PanelModel 转交；等待设备读数更新。
并发及生命周期：Toggle setter 主线程触发。
边界条件：控件 disabled 条件由 body 统一设置。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-13-closure-button-action-onexpand-closure-sig1"></a>
### <code>PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@button-action-onexpand</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13.closure@button-action-onexpand#closure#closure()#callsite#Button(action: onExpand)
完整签名：closure()；源码闭包类型：() -> some View；起止行：145–150；访问级别：internal；所属类型/上下文：PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13。
功能与设计目的：绘制展开/收起 chevron 按钮。
输入参数：无；捕获 expanded。
返回值与错误：some View。
实现流程：按 expanded 选 chevron.up/down；加圆形背景。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-13#closure#closure()#callsite#HStack(spacing: 13)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：箭头只表达当前 expanded 值。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-body-closure-overlay-closure-sig1"></a>
### <code>PortMonitorRow.body.closure@overlay</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body.closure@overlay#closure#closure()#callsite#.overlay
完整签名：closure()；源码闭包类型：() -> some View；起止行：167–171；访问级别：internal；所属类型/上下文：PortMonitorRow.body。
功能与设计目的：非紧凑模式下绘制卡片边框。
输入参数：无；捕获 compact。
返回值与错误：some View 或空内容。
实现流程：compact 为 false 时画圆角描边。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：compact 时不绘制。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-expandeddetails-closure-vstack-alignment-leading-spacing-11-closure-sig1"></a>
### <code>PortMonitorRow.expandedDetails.closure@vstack-alignment-leading-spacing-11</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.expandedDetails.closure@vstack-alignment-leading-spacing-11#closure#closure()#callsite#VStack(alignment: .leading, spacing: 11)
完整签名：closure()；源码闭包类型：() -> some View；起止行：184–192；访问级别：private；所属类型/上下文：PortMonitorRow.expandedDetails。
功能与设计目的：组合 Divider 与三项数据区。
输入参数：无；捕获 port。
返回值与错误：some View。
实现流程：画 Divider；HStack 调 metric 输出电压、电流、功率；顶部 padding。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.expandedDetails#getter#private var expandedDetails: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.expandedDetails.closure@vstack-alignment-leading-spacing-11.closure@hstack-alignment-top-spacing-0#closure#closure()#callsite#HStack(alignment: .top, spacing: 0)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：expandedDetails 由 body 展开分支控制。
算法及性能：固定三项。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-expandeddetails-closure-vstack-alignment-leading-spacing-11-closure-hstack-alignment-top-spacing-0-closure-sig1"></a>
### <code>PortMonitorRow.expandedDetails.closure@vstack-alignment-leading-spacing-11.closure@hstack-alignment-top-spacing-0</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.expandedDetails.closure@vstack-alignment-leading-spacing-11.closure@hstack-alignment-top-spacing-0#closure#closure()#callsite#HStack(alignment: .top, spacing: 0)
完整签名：closure()；源码闭包类型：() -> some View；起止行：186–191；访问级别：private；所属类型/上下文：PortMonitorRow.expandedDetails.closure@vstack-alignment-leading-spacing-11。
功能与设计目的：横向排放电压、电流和功率。
输入参数：无；捕获 port。
返回值与错误：some View。
实现流程：三个 metric 调用并加 Spacer。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.expandedDetails.closure@vstack-alignment-leading-spacing-11#closure#closure()#callsite#VStack(alignment: .leading, spacing: 11)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：间距固定为零。
算法及性能：O(1)，固定三项。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-monitorcomponents-portmonitorrow-metric-closure-vstack-alignment-leading-spacing-4-closure-sig1"></a>
### <code>PortMonitorRow.metric(_:_:).closure@vstack-alignment-leading-spacing-4</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.metric(_:_:).closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)
完整签名：closure()；源码闭包类型：() -> some View；起止行：197–200；访问级别：private；所属类型/上下文：PortMonitorRow.metric(_:_:)。
功能与设计目的：显示详情指标标签和格式化值。
输入参数：无；捕获 title/value。
返回值与错误：some View。
实现流程：两行 Text，value 使用 monospacedDigit。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#PortMonitorRow.metric(_:_:)#method#private func metric(_ title: String, _ value: String) -> some View</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：value 已在 expandedDetails 决定是否为破折号。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

