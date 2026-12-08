# ClockSchedule.swift 实现说明

源码：`src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift`；源码版本：`5ce95d67116dd8ab943c62da124c6caaa9387a89`。

## 文件职责与时钟行为

ClockRule 以设备、端口、每日/单次和墙钟时刻描述关闭规则。ClockSchedule 使用 `Calendar.autoupdatingCurrent` 和主 RunLoop 一次性 Timer；到点时最多补执行两小时，离线最多等五分钟。正在执行的规则若应用中断，不会自动重发。写入和执行失败会更新 outcome/feedback。ClockScheduleView 只读 schedule 状态并提交 add/remove。

当前源码索引没有 ClockSchedule 的直接测试。CSV 在 `ClockSchedule.add` 行关联的 CaptureTests/PowerHistoryTests 验证采集统计和历史，不覆盖定时规则；这些测试未在本轮执行。

## 实现体

<a id="sym-clockschedule-clockrule-target-getter-sig1"></a>
### <code>ClockRule.target</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockRule.target#getter#var target: String { get }
完整签名：`var target: String { get }`；起止行：18–18；访问级别：internal；所属类型：ClockRule。
功能与设计目的：将可选端口映射为端口名或“全部口”。
输入参数：无；读取 port。
返回值与错误：String；nil 映射“全部口”，否则调用 PortData.portName。
实现流程：对 port 使用 Optional.map；nil 时取默认文案。
调用关系：调用者未由 CSV 记录；被调 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -> String。
状态与副作用：无。
并发及生命周期：同步只读。
边界条件：非 nil 端口范围由规则创建及载入路径约束；getter 本身不校验。
算法及性能：O(1)。
需求及验证证据：需求编号未关联；未找到直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockrule-time-getter-sig1"></a>
### <code>ClockRule.time</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockRule.time#getter#var time: String { get }
完整签名：`var time: String { get }`；起止行：19–19；访问级别：internal；所属类型：ClockRule。
功能与设计目的：将小时与分钟格式化为规则显示时刻。
输入参数：无；读取 hour、minute。
返回值与错误：String，格式 `%02d:%02d`；不抛错。
实现流程：使用 String(format:) 插入小时和分钟。
调用关系：CSV 未记录直接调用关系。
状态与副作用：无。
并发及生命周期：同步只读。
边界条件：字段越界时仍按格式化 API 输出，不做范围校验。
算法及性能：O(1) 格式化；分配一个结果字符串。
需求及验证证据：需求编号未关联；未找到直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockrule-occurrence-from-direction-method-sig1"></a>
### <code>ClockRule.occurrence(from:direction:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockRule.occurrence(from:direction:)#method#func occurrence(from date: Date, direction: Calendar.SearchDirection = .forward) -> Date?
完整签名：`func occurrence(from date: Date, direction: Calendar.SearchDirection = .forward) -> Date?`；起止行：21–24；访问级别：internal；所属类型：ClockRule。
功能与设计目的：寻找从给定日期开始、匹配规则小时和分钟的日历 occurrence。
输入参数：date：搜索基准；direction：Calendar 搜索方向，默认 `.forward`。
返回值与错误：Date?；日历找不到严格匹配时 nil；不抛错。
实现流程：取自动更新时区 Calendar；匹配 hour/minute/second=0；采用 strict 匹配和 repeatedTimePolicy.first；按 direction 搜索。
调用关系：当前 CSV 未记录直接调用者或被调者 Symbol_ID。
状态与副作用：无。
并发及生命周期：同步查询系统日历。
边界条件：夏令时不存在的墙钟时刻可返回 nil；重复时刻选择第一次。
算法及性能：由 Foundation Calendar 搜索；复杂度与日历实现相关，未实测。
需求及验证证据：需求编号未关联；未找到直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockschedule-init-rules-initializer-sig1"></a>
### <code>ClockSchedule.init(rules:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.init(rules:)#initializer#init(rules: [ClockRule])
完整签名：`init(rules: [ClockRule])`；起止行：43–43；访问级别：internal；所属类型：ClockSchedule。
功能与设计目的：用持久化规则初始化 ObservableObject 调度状态。
输入参数：rules：初始 ClockRule 数组。
返回值与错误：初始化 ClockSchedule；不抛错。
实现流程：将 rules 保存到实例状态；error、running、timer、attempts、awake 使用声明默认值。
调用关系：CSV 未记录直接调用者。
状态与副作用：保存规则数组；不启动 Timer，需 resume()。
并发及生命周期：同步初始化；对象生命周期由控制器持有。
边界条件：不在此处重算 next 或校验规则。
算法及性能：O(1) 保存数组值；Swift Array 采用值语义/COW。
需求及验证证据：需求编号未关联；未找到直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockschedule-resume-method-sig1"></a>
### <code>ClockSchedule.resume()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.resume()#method#func resume()
完整签名：`func resume()`；起止行：45–48；访问级别：internal；所属类型：ClockSchedule。
功能与设计目的：启用调度并立即扫描已到期规则。
输入参数：无。
返回值与错误：Void；不抛错。
实现流程：设 awake=true；调用 step()。
调用关系：直接被调 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.step()#method#func step()；调用者未由索引定位。
状态与副作用：改变 awake；step 可能保存规则、发布反馈、启动设备命令并重设 Timer。
并发及生命周期：同步入口；step 发起的设备操作在独立 Task 中执行。
边界条件：重复 resume 仍会再次 step，不另作去重。
算法及性能：调用 step，遍历规则 O(r)。
需求及验证证据：需求编号 R-09；未找到 ClockSchedule 直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockschedule-suspend-method-sig1"></a>
### <code>ClockSchedule.suspend()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.suspend()#method#func suspend()
完整签名：`func suspend()`；起止行：50–54；访问级别：internal；所属类型：ClockSchedule。
功能与设计目的：暂停时钟检查并移除待触发 Timer。
输入参数：无。
返回值与错误：Void；不抛错。
实现流程：设 awake=false；invalidate 当前 Timer；将 timer 置 nil。
调用关系：当前 CSV 未记录直接调用者/被调者 Symbol_ID。
状态与副作用：改变 awake 与 timer；不取消已进入 attempts 的设备任务。
并发及生命周期：同步调用；已启动 Task 按自身完成流程继续。
边界条件：timer 为 nil 时 invalidate 不执行。
算法及性能：O(1)。
需求及验证证据：需求编号未关联；未找到直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockschedule-add-device-port-daily-time-method-sig1"></a>
### <code>ClockSchedule.add(device:port:daily:time:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.add(device:port:daily:time:)#method#func add(device: String, port: Int?, daily: Bool, time: Date)
完整签名：`func add(device: String, port: Int?, daily: Bool, time: Date)`；起止行：56–62；访问级别：internal；所属类型：ClockSchedule。
功能与设计目的：创建单次或每日端口关闭规则并保存。
输入参数：device：设备 ID；port：1...4 或 nil 表示全部口；daily：是否每日；time：提取墙钟小时/分钟的 Date。
返回值与错误：Void；保存错误由 persist 转为 error 状态，不向调用者抛出。
实现流程：从自动时区 Calendar 提取 hour/minute；字段缺失则返回；构造 ClockRule 并计算 next；保存成功后 step，失败后 arm。
调用关系：直接被调 Symbol_ID：ClockSchedule.arm()、ClockSchedule.persist(_:keepInMemoryOnFailure:)、ClockSchedule.step()，完整身份见对应条目 Symbol_ID；调用者 CSV 未记录。
状态与副作用：新增规则或发布保存错误；可能启动/重排 Timer 及到期任务。
并发及生命周期：同步更新规则；设备关闭命令由后续 step/fire 的 Task 执行。
边界条件：Calendar 无法给出 hour/minute 时不新增；port 范围未在 add 中验证。
算法及性能：规则数组追加/持久化成本随规则数与编码大小增长；未实测。
需求及验证证据：需求编号 R-09；CSV 所列 CaptureTests/PowerHistoryTests 验证底层采集/历史，不覆盖 add；本轮未执行测试或构建。

<a id="sym-clockschedule-clockschedule-remove-method-sig1"></a>
### <code>ClockSchedule.remove(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.remove(_:)#method#func remove(_ id: UUID)
完整签名：`func remove(_ id: UUID)`；起止行：64–72；访问级别：internal；所属类型：ClockSchedule。
功能与设计目的：持久化移除指定规则；保存成功后取消对应执行任务。
输入参数：id：ClockRule UUID。
返回值与错误：Void；persist 失败由 error 状态呈现。
实现流程：以 filter 生成不含 id 的规则数组并 persist；成功则取消 attempts[id]、移除 running 并 step；失败则 arm。
调用关系：直接调用者 Symbol_ID：ClockScheduleView.body 的移除按钮闭包；直接被调者 Symbol_ID：ClockSchedule.persist(_:keepInMemoryOnFailure:)、ClockSchedule.step()、ClockSchedule.arm()。
状态与副作用：保存规则数组；可能取消任务、变更 running、重排 Timer。
并发及生命周期：同步更新；被取消 Task 的底层设备调用取消响应由 DeviceSession/API 决定。
边界条件：目标 ID 不存在时仍尝试保存过滤后的等价数组。
算法及性能：filter O(r)，保存开销随序列化规则数增长。
需求及验证证据：需求编号 R-09；未找到 ClockSchedule 直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockschedule-remove-closure-if-persist-rules-filter-closure-sig1"></a>
### <code>ClockSchedule.remove(_:).closure@if-persist-rules-filter</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.remove(_:).closure@if-persist-rules-filter#closure#closure($0)#callsite#if persist(rules.filter
完整签名：`closure($0)`；源码闭包类型：`(ClockRule) -> Bool`；起止行：65–65；访问级别：internal；所属类型/上下文：ClockSchedule.remove(_:).
功能与设计目的：保留 ID 不等于待移除 id 的规则。
输入参数：单条 ClockRule。
返回值与错误：Bool；不匹配时 true。
实现流程：比较 rule.id 与捕获的 id。
调用关系：直接调用者 Symbol_ID：ClockSchedule.remove(_:)；直接被调者：无；Swift Array.filter 同步回调。
状态与副作用：不写状态；filter 创建新数组。
并发及生命周期：同步非逃逸闭包。
边界条件：重复 ID 项会一并排除。
算法及性能：O(r)，输出空间 O(r)。
需求及验证证据：需求编号 R-09；无直接测试；本轮未执行测试或构建。
父实现体：ClockSchedule.remove(_:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.remove(_:)#method#func remove(_ id: UUID)。
语法位置：`rules.filter`；源码定位 L65。
触发条件：remove 调用时由 filter 按规则项执行。
捕获值：id。
输入输出与状态变化：输入 ClockRule；返回保留判定；不改变 rules 原数组。

<a id="sym-clockschedule-clockschedule-didforgetdevice-method-sig1"></a>
### <code>ClockSchedule.didForgetDevice(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.didForgetDevice(_:)#method#func didForgetDevice(_ device: String)
完整签名：`func didForgetDevice(_ device: String)`；起止行：74–81；访问级别：internal；所属类型：ClockSchedule。
功能与设计目的：设备被遗忘时取消其任务并从内存规则集中移除。
输入参数：device：设备 ID。
返回值与错误：Void；不抛错。
实现流程：遍历该设备规则并取消对应 attempt、移除 running；removeAll 删除规则；调用 step。
调用关系：直接被调 Symbol_ID：ClockSchedule.step() 与 rules.removeAll 闭包；直接调用者由 TrayController 遗忘设备流程触发。
状态与副作用：取消匹配任务、改变 running/rules；重新扫描并重设调度 Timer；本方法不直接调用 save。
并发及生命周期：同步状态操作；取消的异步设备任务依 API 取消行为结束。
边界条件：没有匹配规则时仍执行 removeAll 和 step。
算法及性能：规则遍历 O(r)，删除 O(r)。
需求及验证证据：需求编号未关联；未找到直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockschedule-didforgetdevice-closure-rules-removeall-closure-sig1"></a>
### <code>ClockSchedule.didForgetDevice(_:).closure@rules-removeAll</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.didForgetDevice(_:).closure@rules-removeall#closure#closure($0)#callsite#rules.removeAll
完整签名：`closure($0)`；源码闭包类型：`(ClockRule) -> Bool`；起止行：79–79；访问级别：internal；所属类型/上下文：ClockSchedule.didForgetDevice(_:).
功能与设计目的：删除属于被遗忘设备的规则。
输入参数：一条 ClockRule。
返回值与错误：Bool；设备 ID 不等于捕获 device 时保留。
实现流程：比较 rule.device 与 device。
调用关系：直接调用者 Symbol_ID：ClockSchedule.didForgetDevice(_:)；直接被调者：无；Array.removeAll 同步回调。
状态与副作用：谓词本身只比较；removeAll 原地修改 rules。
并发及生命周期：同步非逃逸闭包。
边界条件：同一设备所有匹配规则均删除。
算法及性能：O(r) 时间，原地删除。
需求及验证证据：需求编号未关联；无直接测试；本轮未执行测试或构建。
父实现体：ClockSchedule.didForgetDevice(_:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.didForgetDevice(_:)#method#func didForgetDevice(_ device: String)。
语法位置：`rules.removeAll`；源码定位 L79。
触发条件：设备遗忘动作同步调用。
捕获值：device。
输入输出与状态变化：输入 ClockRule；返回保留判定；外层 removeAll 据此改写 rules。

<a id="sym-clockschedule-clockschedule-timezonechanged-method-sig1"></a>
### <code>ClockSchedule.timeZoneChanged()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.timeZoneChanged()#method#func timeZoneChanged()
完整签名：`func timeZoneChanged()`；起止行：83–100；访问级别：internal；所属类型：ClockSchedule。
功能与设计目的：时区变化后重算每日规则的墙钟 occurrence。
输入参数：无。
返回值与错误：Void；保存失败通过 error 属性呈现。
实现流程：非 awake 返回；复制 rules；只重算 daily 且无 pendingSince 的项；若今天已 due 则从当天 23:59:59 后搜索；更改后持久化，失败 arm 后返回；成功后 step 并 arm。
调用关系：直接被调 Symbol_ID：ClockSchedule.arm()、persist(_:keepInMemoryOnFailure:)、step()、闭包 usedToday.map；框架由系统时区变更入口触发，具体注册方在本文件未定义。
状态与副作用：更新 next、可能保存规则、扫描到期项并安排 Timer。
并发及生命周期：同步处理，calendar 随系统当前时区更新。
边界条件：awake=false 无操作；pending 规则不改 next；同日已执行的每日规则跳过当日剩余 occurrence。
算法及性能：扫描规则 O(r)；日期计算由 Calendar 执行，耗时未测。
需求及验证证据：需求编号未关联；未找到直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockschedule-timezonechanged-closure-let-usedtoday-rule-lastdue-map-closure-sig1"></a>
### <code>ClockSchedule.timeZoneChanged().closure@let-usedToday-rule-lastDue-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.timeZoneChanged().closure@let-usedtoday-rule-lastdue-map#closure#closure($0)#callsite#let usedToday = rule.lastDue.map
完整签名：`closure($0)`；源码闭包类型：`(Date) -> Bool`；起止行：90–90；访问级别：internal；所属类型/上下文：ClockSchedule.timeZoneChanged().
功能与设计目的：判断规则是否已在当前日历日执行。
输入参数：lastDue Date。
返回值与错误：Bool；Calendar.isDate 判断是否同日。
实现流程：以自动时区 Calendar 将 lastDue 与 now 比较；lastDue=nil 时外层 ?? false。
调用关系：直接调用者 Symbol_ID：ClockSchedule.timeZoneChanged()；直接被调者：Calendar.isDate。
状态与副作用：无写入。
并发及生命周期：同步非逃逸 Optional.map 闭包。
边界条件：lastDue 缺失时 map 不运行，usedToday=false。
算法及性能：O(1) 日历比较。
需求及验证证据：未关联需求编号；无直接测试；本轮未执行测试或构建。
父实现体：ClockSchedule.timeZoneChanged()；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.timeZoneChanged()#method#func timeZoneChanged()。
语法位置：`rule.lastDue.map`；源码定位 L90。
触发条件：rule.lastDue 非 nil 时同步执行。
捕获值：calendar、now。
输入输出与状态变化：输入 lastDue；返回同日判定；不改变外部状态。

<a id="sym-clockschedule-clockschedule-arm-method-sig1"></a>
### <code>ClockSchedule.arm()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.arm()#method#private func arm()
完整签名：`private func arm()`；起止行：102–116；访问级别：private；所属类型：ClockSchedule。
功能与设计目的：将下一次规则时间或 pending 截止时间装入单次 Timer。
输入参数：无；读取 awake、rules、pendingLimit。
返回值与错误：Void；不抛错。
实现流程：invalidate 并清旧 Timer；awake=false 返回；为每条规则选 pendingSince+pendingLimit 或 next，过滤未来时间取最早；无候选返回；创建 repeats=false Timer，加入主 RunLoop common mode 并保存引用。
调用关系：直接调用者包括 add/remove/step/finish/timeZoneChanged；直接被调者：闭包 compactMap、filter、Timer 回调闭包；明确 Symbol_ID 由当前 CSV 记录于这些调用者条目。
状态与副作用：失效旧 Timer、可能创建并注册新 Timer。
并发及生命周期：Timer 在主 RunLoop common mode 到期；闭包弱捕获 self。
边界条件：休眠或无未来日期时不保留 Timer；最小 delay 为 0.5 秒。
算法及性能：扫描规则 O(r)，Timer 额外空间 O(1)。
需求及验证证据：需求编号未关联；未找到 ClockSchedule 直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockschedule-arm-closure-let-next-rules-compactmap-closure-sig1"></a>
### <code>ClockSchedule.arm().closure@let-next-rules-compactMap</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.arm().closure@let-next-rules-compactmap#closure#closure(rule)#callsite#let next = rules.compactMap
完整签名：`closure(rule)`；源码闭包类型：`(ClockRule) -> Date?`；起止行：107–109；访问级别：private；所属类型/上下文：ClockSchedule.arm().
功能与设计目的：为每条规则生成 pending 截止时间或 next 日期候选。
输入参数：ClockRule。
返回值与错误：Date?；优先 pendingSince+pendingLimit，否则返回 rule.next。
实现流程：对 pendingSince 执行 map 加五分钟；nil 时回退 rule.next；compactMap 丢弃 nil。
调用关系：直接调用者 Symbol_ID：ClockSchedule.arm()；直接被调者：下两条 Optional.map 与 filter 闭包。
状态与副作用：无写入；构造候选日期数组。
并发及生命周期：同步集合处理，非逃逸。
边界条件：pendingSince 存在时覆盖 next 作为 timer 依据。
算法及性能：O(r)，输出最多 r 个日期。
需求及验证证据：需求编号未关联；无直接测试；本轮未执行测试或构建。
父实现体：ClockSchedule.arm()；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.arm()#method#private func arm()。
语法位置：`rules.compactMap`；源码定位 L107–L109。
触发条件：arm 扫描每条规则时同步调用。
捕获值：pendingLimit。
输入输出与状态变化：输入 ClockRule；返回候选 Date?；不改规则。

<a id="sym-clockschedule-clockschedule-arm-closure-let-next-rules-compactmap-closure-rule-pendingsince-map-closure-sig1"></a>
### <code>ClockSchedule.arm().closure@let-next-rules-compactMap.closure@rule-pendingSince-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.arm().closure@let-next-rules-compactmap.closure@rule-pendingsince-map#closure#closure($0)#callsite#rule.pendingSince.map
完整签名：`closure($0)`；源码闭包类型：`(Date) -> Date`；起止行：108–108；访问级别：private；所属类型/上下文：ClockSchedule.arm().closure@let-next-rules-compactMap。
功能与设计目的：把 pendingSince 转成五分钟等待截止时间。
输入参数：pendingSince Date。
返回值与错误：Date，增加 ClockSchedule.pendingLimit。
实现流程：调用 addingTimeInterval。
调用关系：直接调用者 Symbol_ID：ClockSchedule.arm().closure@let-next-rules-compactMap；被调者：Date.addingTimeInterval。
状态与副作用：无写入。
并发及生命周期：同步 Optional.map 闭包。
边界条件：仅 pendingSince 非 nil 时执行。
算法及性能：O(1)。
需求及验证证据：未关联需求编号；无直接测试；本轮未执行测试或构建。
父实现体：ClockSchedule.arm().closure@let-next-rules-compactMap；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.arm().closure@let-next-rules-compactmap#closure#closure(rule)#callsite#let next = rules.compactMap。
语法位置：`rule.pendingSince.map`；源码定位 L108。
触发条件：pendingSince 有值时调用。
捕获值：Self.pendingLimit。
输入输出与状态变化：输入 Date；输出截止 Date；无状态写入。

<a id="sym-clockschedule-clockschedule-arm-closure-filter-closure-sig1"></a>
### <code>ClockSchedule.arm().closure@let-next-rules-compactMap.closure@filter</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.arm().closure@filter#closure#closure($0)#callsite#}.filter
完整签名：`closure($0)`；源码闭包类型：`(Date) -> Bool`；起止行：109–109；访问级别：private；所属类型/上下文：ClockSchedule.arm().closure@let-next-rules-compactMap。
功能与设计目的：排除不晚于当前时间的日期候选。
输入参数：候选 Date。
返回值与错误：Bool；只保留大于 now 的日期。
实现流程：比较候选与捕获 now。
调用关系：直接调用者 Symbol_ID：ClockSchedule.arm().closure@let-next-rules-compactMap；被调者：无；Swift filter 同步调用。
状态与副作用：无写入。
并发及生命周期：同步非逃逸。
边界条件：等于 now 的日期被过滤。
算法及性能：O(r)，输出数组不超过输入数。
需求及验证证据：未关联需求编号；无直接测试；本轮未执行测试或构建。
父实现体：ClockSchedule.arm()；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.arm()#method#private func arm()</code>。
语法位置：`compactMap` 结果后的 `filter`；源码定位 L109。
触发条件：每个非 nil 日期候选经 filter 时执行。
捕获值：now。
输入输出与状态变化：输入 Date；输出未来判定；无状态写入。

<a id="sym-clockschedule-clockschedule-arm-closure-let-timer-timer-timeinterval-max-0-5-next-timeintervalsince-now-repeats-false-closure-sig1"></a>
### <code>ClockSchedule.arm().closure@let-timer-Timer-timeInterval</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.arm().closure@let-timer-timer-timeinterval-max-0-5-next-timeintervalsince-now-repeats-false#closure#closure()#callsite#let timer = Timer(timeInterval: max(0.5, next.timeIntervalSince(now)), repeats: false)
完整签名：`closure()`；源码闭包类型：`(Timer) -> Void`；起止行：111–113；访问级别：private；所属类型/上下文：ClockSchedule.arm().
功能与设计目的：Timer 到期后调用 step 重新扫描规则。
输入参数：Timer 对象；闭包不读取参数。
返回值与错误：Void；不抛错。
实现流程：弱捕获 self；Timer 回调时可选调用 self.step()。
调用关系：直接调用者 Symbol_ID：ClockSchedule.arm()；直接被调者 Symbol_ID：ClockSchedule.step()；框架动态调用：Foundation Timer 在 RunLoop 到期时调用。
状态与副作用：可能推进规则、反馈、发起关闭任务并重排 Timer。
并发及生命周期：在主 RunLoop common mode 注册；弱捕获避免 Timer 闭包强持有调度器。
边界条件：self 已释放时不调用 step。
算法及性能：O(1) 回调转发，后续 step O(r)。
需求及验证证据：未关联需求编号；无直接测试；本轮未执行测试或构建。
父实现体：ClockSchedule.arm()；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.arm()#method#private func arm()。
语法位置：`Timer(timeInterval:..., repeats: false)`；源码定位 L111–L113。
触发条件：Timer 到期。
捕获值：弱引用 self。
输入输出与状态变化：输入 Timer；返回 Void；通过 step 间接改变 schedule 状态。

<a id="sym-clockschedule-clockschedule-step-method-sig1"></a>
### <code>ClockSchedule.step()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.step()#method#func step()
完整签名：`func step()`；起止行：118–156；访问级别：internal；所属类型：ClockSchedule。
功能与设计目的：处理到期规则、离线等待、超时放弃和设备命令排程。
输入参数：无；读取 awake、rules、attempts、connectedSession。
返回值与错误：Void；保存错误记录在 error；异步命令错误由 finish 记录。
实现流程：非 awake 返回；复制规则并逐条检查 due；已中断执行、超过 lateLimit、等待超过 pendingLimit 三类分别 consume；已在 attempts 的规则保持执行中；有 session 则加入 ready，无 session 标等待；先持久化更新；再发 skipped feedback、fire ready 并 arm。
调用关系：CSV 直接调用者：ClockSchedule.add、arm、didForgetDevice、remove、resume、timeZoneChanged；直接被调者：arm、consume、fire、persist。
状态与副作用：变更 rules/outcome/pendingSince，触发 save、feedback、异步 session 命令及 Timer。
并发及生命周期：自身同步运行；fire 将设备调用放入 MainActor Task；每次 Timer 触发重新扫描。
边界条件：awake=false 返回；过期、中断及离线超时均消费本次；保存失败时停止本轮派发并 arm。
算法及性能：规则遍历 O(r)，ready/skipped 数量不超过 r；资源耗时未实测。
需求及验证证据：需求编号 R-09；未找到 ClockSchedule 直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockschedule-consume-due-result-method-sig1"></a>
### <code>ClockSchedule.consume(_:due:result:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.consume(_:due:result:)#method#private static func consume(_ rule: inout ClockRule, due: Date, result: String)
完整签名：`private static func consume(_ rule: inout ClockRule, due: Date, result: String)`；起止行：158–163；访问级别：private；所属类型：ClockSchedule。
功能与设计目的：记录某次 due 已消费并推进每日规则。
输入参数：rule：可变规则；due：本次到期时间；result：结果文案。
返回值与错误：Void；不抛错。
实现流程：写 lastDue；清 pendingSince；daily 时从 due+1 秒计算下一次 occurrence，否则 next=nil；写 outcome。
调用关系：CSV 直接调用者：ClockSchedule.step()、finish(_:due:failure:)；直接被调者：ClockRule.occurrence(from:direction:)。
状态与副作用：修改传入 ClockRule 的四个状态字段。
并发及生命周期：同步静态辅助函数。
边界条件：每日 occurrence 可为 nil；一次性规则 next 必为 nil。
算法及性能：单次日期计算 O(1) 视为日历查询；实际成本未测。
需求及验证证据：需求编号未关联；未找到直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockschedule-fire-due-deadline-session-method-sig1"></a>
### <code>ClockSchedule.fire(_:due:deadline:session:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.fire(_:due:deadline:session:)#method#private func fire(_ rule: ClockRule, due: Date, deadline: Date, session: DeviceSession)
完整签名：`private func fire(_ rule: ClockRule, due: Date, deadline: Date, session: DeviceSession)`；起止行：165–176；访问级别：private；所属类型：ClockSchedule。
功能与设计目的：执行已准备好的定时关端口命令。
输入参数：rule、due、deadline、已连接 session。
返回值与错误：Void；设备错误转换成 failure String 后传给 finish。
实现流程：插入 running；为 rule.id 创建 MainActor Task；调用 closeScheduledPorts，port 从 1 基转为 0 基；catch 错误；调用 finish。
调用关系：直接调用者 ClockSchedule.step()；直接被调者 DeviceSession.closeScheduledPorts、ClockSchedule.finish(_:due:failure:) 和两个闭包。
状态与副作用：创建并保存 Task，发出蓝牙设备命令；更新 running/attempts。
并发及生命周期：任务由 attempts 按 UUID 持有；闭包弱捕获 self。
边界条件：rule.port=nil 传 nil 表示全部口；deadline 传给 DeviceSession。
算法及性能：O(1) 创建与登记任务；设备调用耗时未知。
需求及验证证据：需求编号 R-09；无直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockschedule-fire-due-deadline-session-closure-attempts-rule-id-task-closure-sig1"></a>
### <code>ClockSchedule.fire(_:due:deadline:session:).closure@attempts[rule.id] = Task</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.fire(_:due:deadline:session:).closure@attempts-rule-id-task#closure#closure()#callsite#attempts[rule.id] = Task
完整签名：`closure()`；源码闭包类型：`() async -> Void`；起止行：167–175；访问级别：private；所属类型/上下文：ClockSchedule.fire(_:due:deadline:session:)。
功能与设计目的：异步执行设备关闭命令并汇报成功/失败。
输入参数：无显式参数；捕获 rule、due、deadline、session。
返回值与错误：Void；内部捕获命令错误，不向 Task 外抛出。
实现流程：初始化 failure=nil；await closeScheduledPorts；catch 写 failure；弱引用 self 调 finish。
调用关系：直接调用者 fire；直接被调者下一级端口 map 闭包、DeviceSession.closeScheduledPorts、finish；Swift Task/MainActor 动态执行。
状态与副作用：执行设备命令；完成后更新 rule 状态、反馈及持久化。
并发及生命周期：MainActor Task，attempts[id] 强持有至完成；self 弱捕获。
边界条件：closeScheduledPorts 抛错时将错误描述交给 finish。
算法及性能：单任务；命令时间由设备会话与 deadline 决定，未实测。
需求及验证证据：R-09；无直接测试；本轮未执行测试或构建。
父实现体：ClockSchedule.fire(_:due:deadline:session:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.fire(_:due:deadline:session:)#method#private func fire(_ rule: ClockRule, due: Date, deadline: Date, session: DeviceSession)。
语法位置：`attempts[rule.id] = Task`；源码定位 L167–L175。
触发条件：step 将连通且到期的规则加入 ready 后调用 fire。
捕获值：rule、due、deadline、session；弱捕获 self。
输入输出与状态变化：无显式输入；Task 返回 Void；调用 finish 改变规则结果。

<a id="sym-clockschedule-clockschedule-fire-due-deadline-session-closure-attempts-rule-id-task-closure-try-await-session-closescheduledports-rule-port-map-closure-sig1"></a>
### <code>ClockSchedule.fire(_:due:deadline:session:).closure@attempts[rule.id] = Task.closure@rule.port.map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.fire(_:due:deadline:session:).closure@attempts-rule-id-task.closure@try-await-session-closescheduledports-rule-port-map#closure#closure($0)#callsite#try await session.closeScheduledPorts(rule.port.map
完整签名：`closure($0)`；源码闭包类型：`(Int) -> Int`；起止行：170–170；访问级别：private；所属类型/上下文：ClockSchedule.fire(_:due:deadline:session:).closure@attempts[rule.id] = Task。
功能与设计目的：将 ClockRule 的 1 基端口号转换为设备 API 使用的 0 基索引。
输入参数：端口号 Int。
返回值与错误：Int，返回 port-1；不抛错。
实现流程：对非 nil rule.port 执行减一；nil 保持 nil。
调用关系：直接调用者 Task 闭包；被调者：无；Optional.map 同步执行。
状态与副作用：无写入。
并发及生命周期：同步 Optional.map，包含在异步命令表达式内。
边界条件：nil 端口表示全部口。
算法及性能：O(1)。
需求及验证证据：R-09；无直接测试；本轮未执行测试或构建。
父实现体：ClockSchedule.fire(_:due:deadline:session:) 的 Task 闭包；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.fire(_:due:deadline:session:).closure@attempts-rule-id-task#closure#closure()#callsite#attempts[rule.id] = Task。
语法位置：`rule.port.map { $0 - 1 }`；源码定位 L170。
触发条件：closeScheduledPorts 求值参数时；port 非 nil 执行。
捕获值：无外部值；读取闭包参数。
输入输出与状态变化：输入 1 基端口；返回 0 基端口；无状态变化。

<a id="sym-clockschedule-clockschedule-finish-due-failure-method-sig1"></a>
### <code>ClockSchedule.finish(_:due:failure:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.finish(_:due:failure:)#method#private func finish(_ id: UUID, due: Date, failure: String?)
完整签名：`private func finish(_ id: UUID, due: Date, failure: String?)`；起止行：178–192；访问级别：private；所属类型：ClockSchedule。
功能与设计目的：按设备命令结果完成规则状态并发布反馈。
输入参数：id：规则 UUID；due：原到期时刻；failure：可选错误描述。
返回值与错误：Void；持久化错误由 persist 保存至 error。
实现流程：清 attempts/running；查找 ID 与 next 同时匹配 due 的规则；复制 rules；failure 存在时消费为失败并反馈，否则记设备已确认关闭；持久化并 arm。
调用关系：直接调用者 fire Task 闭包；直接被调者 consume、persist、arm、firstIndex 闭包。
状态与副作用：更新规则、lastDue/next/outcome，发布 feedback，保存并重排 Timer。
并发及生命周期：由 fire 的 MainActor Task 调用。
边界条件：规则已删除或 next 已改变时 return，避免旧完成结果覆盖新规则。
算法及性能：规则查找 O(r)，数组复制/保存随 r 增长。
需求及验证证据：R-09；未找到直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockschedule-finish-due-failure-closure-guard-let-i-rules-firstindex-where-closure-sig1"></a>
### <code>ClockSchedule.finish(_:due:failure:).closure@rules.firstIndex(where:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.finish(_:due:failure:).closure@guard-let-i-rules-firstindex-where#closure#closure($0)#callsite#guard let i = rules.firstIndex(where:
完整签名：`closure($0)`；源码闭包类型：`(ClockRule) -> Bool`；起止行：181–181；访问级别：private；所属类型/上下文：ClockSchedule.finish(_:due:failure:)。
功能与设计目的：只接受仍处于本次 due 的规则完成回调。
输入参数：一条 ClockRule。
返回值与错误：Bool；id 相同且 next 等于 due 才 true。
实现流程：同时比较规则 UUID 与 Date。
调用关系：直接调用者 finish；被调者：无；Array.firstIndex(where:) 同步调用。
状态与副作用：无写入；决定后续是否覆盖规则状态。
并发及生命周期：同步非逃逸闭包。
边界条件：已删除/重设 next 的规则不会匹配。
算法及性能：O(r) 最坏。
需求及验证证据：R-09；无直接测试；本轮未执行测试或构建。
父实现体：ClockSchedule.finish(_:due:failure:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.finish(_:due:failure:)#method#private func finish(_ id: UUID, due: Date, failure: String?)。
语法位置：`rules.firstIndex(where:)`；源码定位 L181。
触发条件：finish 开始校验规则时同步逐项调用。
捕获值：id、due。
输入输出与状态变化：输入 ClockRule；返回仍匹配本次任务的判定；不修改状态。

<a id="sym-clockschedule-clockschedule-persist-keepinmemoryonfailure-method-sig1"></a>
### <code>ClockSchedule.persist(_:keepInMemoryOnFailure:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.persist(_:keepInMemoryOnFailure:)#method#private func persist(_ updated: [ClockRule], keepInMemoryOnFailure: Bool = false) -> Bool
完整签名：`private func persist(_ updated: [ClockRule], keepInMemoryOnFailure: Bool = false) -> Bool`；起止行：195–206；访问级别：private；所属类型：ClockSchedule。
功能与设计目的：调用保存回调并统一提交或报告失败状态。
输入参数：updated：候选规则；keepInMemoryOnFailure：保存失败时是否保留内存态，默认 false。
返回值与错误：Bool；保存成功 true，catch 后 false；错误转为 localizedDescription，不外抛。
实现流程：try save?(updated)；成功替换 rules、清 error 并返回 true；失败按开关可保留 updated，设置错误文本并返回 false。
调用关系：直接调用者 add、remove、step、finish、timeZoneChanged；直接被调者通过 `save` 闭包回调调用方保存配置。
状态与副作用：调用外部保存逻辑；修改 rules/error。
并发及生命周期：同步执行保存闭包；调用方持有该闭包。
边界条件：save 为 nil 时 optional call 不抛错，按成功路径更新内存规则。
算法及性能：O(r) 值复制/编码规模由调用方 save 决定；未实测。
需求及验证证据：需求编号未关联；未找到直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockscheduleview-body-getter-sig1"></a>
### <code>ClockScheduleView.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body#getter#var body: some View { get }
完整签名：`var body: some View { get }`；起止行：216–259；访问级别：internal；所属类型：ClockScheduleView。
功能与设计目的：显示关闭端口、重复频率、钟点、设备规则进度及移除操作。
输入参数：读取 schedule、device、time、daily、port 状态。
返回值与错误：some View；不抛错。
实现流程：构建端口/重复 Picker；添加按钮调用 schedule.add；过滤当前 device 的规则并显示 next/running/pending/outcome；尾部按钮调用 schedule.remove；显示 schedule.error。
调用关系：直接被调 Symbol_ID：本页的 VStack、HStack、Picker、ForEach 与按钮闭包；直接被调者还包括 PortData.portName。
状态与副作用：Picker 绑定局部 @ViewState；添加/移除按钮提交 schedule 操作；其它内容读取 @ObservedObject。
并发及生命周期：SwiftUI body 动态求值；ObservedObject 更新触发重绘。
边界条件：只显示 rule.device 等于当前 device 的记录；next、pending、running、lastDue/outcome 按优先级显示。
算法及性能：按规则数过滤并构造对应视图，O(r)。
需求及验证证据：需求编号未关联；未找到 ClockScheduleView 直接测试；本轮未执行测试或构建。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-sig1"></a>
### <code>ClockScheduleView.body.closure@VStack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)
完整签名：`closure()`；源码闭包类型：ViewBuilder；起止行：217–257；访问级别：internal；所属类型/上下文：ClockScheduleView.body。
功能与设计目的：组合规则输入栏、现有规则及错误提示。
输入参数：无；捕获 schedule、device、port、daily、time。
返回值与错误：ViewBuilder 视图内容；无错误。
实现流程：先绘两行选择/新增控件，再按当前设备过滤并绘每条规则，最后显示 error。
调用关系：父实现体 body；直接被调者：两个 HStack、规则 filter/ForEach 以及 error Text。
状态与副作用：子 Picker/按钮写入绑定值或 schedule。
并发及生命周期：SwiftUI 结果构建器求值。
边界条件：规则列表为空时不生成行；error nil 时不生成错误 Text。
算法及性能：规则区随 rules 数量线性增长。
需求及验证证据：未关联需求；无直接测试；本轮未执行测试或构建。
父实现体：ClockScheduleView.body；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body#getter#var body: some View { get }。
语法位置：`VStack(alignment: .leading, spacing: 12)`；源码定位 L217–L257。
触发条件：SwiftUI body 构建时。
捕获值：schedule、device、time、daily、port。
输入输出与状态变化：无显式参数；返回视图内容；嵌套交互闭包改变绑定/规则。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-sig1"></a>
### <code>ClockScheduleView.body.closure@VStack.closure@HStack#1</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack#closure#closure()#callsite#HStack
完整签名：`closure()`；源码闭包类型：ViewBuilder；起止行：218–227；访问级别：internal；所属类型/上下文：VStack 闭包。
功能与设计目的：并排呈现 port Picker 和 daily Picker。
输入参数：无；捕获 $port、$daily。
返回值与错误：ViewBuilder 内容。
实现流程：先构造关闭口 Picker，再构造重复 Picker。
调用关系：父 VStack；直接被调者：两个 Picker 闭包。
状态与副作用：Picker 通过 Binding 写 port/daily。
并发及生命周期：SwiftUI 构建。
边界条件：固定两项选择器。
算法及性能：固定节点数 O(1)。
需求及验证证据：未关联需求；无直接测试；本轮未执行测试或构建。
父实现体：ClockScheduleView.body.closure@VStack；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)。
语法位置：第一个 HStack；源码定位 L218–L227。
触发条件：VStack 结果构建器求值。
捕获值：port、daily。
输入输出与状态变化：无参数；返回视图；子 Picker 更新绑定。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-picker-selection-port-closure-sig1"></a>
### <code>ClockScheduleView.body.closure@HStack#1.closure@Picker-port</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack.closure@picker-selection-port#closure#closure()#callsite#Picker("关闭", selection: $port) {
完整签名：`closure()`；源码闭包类型：ViewBuilder；起止行：219–222；访问级别：internal；所属类型/上下文：首个 HStack。
功能与设计目的：呈现“全部口”和四个端口选项。
输入参数：无；读取端口选择绑定。
返回值与错误：Picker 内容视图。
实现流程：全部口 tag=0；ForEach 1...4，将 PortData.portName 与 tag(port) 展示。
调用关系：父 HStack；直接被调者：ForEach 闭包、PortData.portName。
状态与副作用：Picker selection Binding 写 ClockScheduleView.port。
并发及生命周期：SwiftUI 构建，选择动作由框架写绑定。
边界条件：port 使用 0 表示全部口，1...4 表示单口。
算法及性能：固定 4 个端口选项。
需求及验证证据：未关联需求；无直接测试；本轮未执行测试或构建。
父实现体：ClockScheduleView.body.closure@HStack#1；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack#closure#closure()#callsite#HStack。
语法位置：`Picker("关闭", selection: $port)`；源码定位 L219–L222。
触发条件：SwiftUI 构建 Picker 内容。
捕获值：port 绑定。
输入输出与状态变化：无显式参数；返回 Picker 内容；用户选项写 port。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-picker-selection-port-closure-foreach-1-4-id-self-closure-sig1"></a>
### <code>ClockScheduleView.body.closure@Picker-port.closure@ForEach</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack.closure@picker-selection-port.closure@foreach-1-4-id-self#closure#closure($0)#callsite#ForEach(1...4, id: \.self)
完整签名：`closure($0)`；源码闭包类型：`(Int) -> Text`；起止行：221–221；访问级别：internal；所属类型/上下文：port Picker。
功能与设计目的：为 1...4 每个端口生成名称和 tag。
输入参数：端口编号。
返回值与错误：Text Picker 项；不抛错。
实现流程：调用 PortData.portName($0)，将编号设为 tag。
调用关系：父 Picker；直接被调 Symbol_ID：PortData.portName（完整 ID 见 body 条目）。
状态与副作用：只构建选项。
并发及生命周期：SwiftUI ForEach 构建。
边界条件：输入由 1...4 固定范围产生。
算法及性能：4 次固定构建。
需求及验证证据：未关联需求；无直接测试；本轮未执行测试或构建。
父实现体：ClockScheduleView.body.closure@HStack#1.closure@Picker-port；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack.closure@picker-selection-port#closure#closure()#callsite#Picker("关闭", selection: $port) {。
语法位置：`ForEach(1...4, id: \.self)`；源码定位 L221。
触发条件：Picker 构建端口选项时每个整数调用。
捕获值：无外层值。
输入输出与状态变化：输入端口编号；返回 Text 项；不改绑定。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-picker-selection-daily-closure-sig1"></a>
### <code>ClockScheduleView.body.closure@HStack#1.closure@Picker-daily</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack.closure@picker-selection-daily#closure#closure()#callsite#Picker("重复", selection: $daily) {
完整签名：`closure()`；源码闭包类型：ViewBuilder；起止行：223–226；访问级别：internal；所属类型/上下文：首个 HStack。
功能与设计目的：构建单次/每天两个重复选项。
输入参数：无；读取 daily 绑定。
返回值与错误：Picker 内容视图。
实现流程：false tag 为“一次”；true tag 为“每天”。
调用关系：父首个 HStack；无本地被调实现体。
状态与副作用：selection Binding 写 ClockScheduleView.daily。
并发及生命周期：SwiftUI 构建。
边界条件：仅提供两个 Bool 值。
算法及性能：固定两项。
需求及验证证据：未关联需求；无直接测试；本轮未执行测试或构建。
父实现体：ClockScheduleView.body.closure@HStack#1；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack#closure#closure()#callsite#HStack。
语法位置：`Picker("重复", selection: $daily)`；源码定位 L223–L226。
触发条件：SwiftUI 构建 Picker 内容。
捕获值：daily 绑定。
输入输出与状态变化：无显式参数；返回 Picker 内容；选择后写 daily。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-sig2"></a>
### <code>ClockScheduleView.body.closure@VStack.closure@HStack#2</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack#closure#closure()#callsite#HStack#occurrence#2
完整签名：`closure()`；源码闭包类型：ViewBuilder；起止行：228–232；访问级别：internal；所属类型/上下文：VStack 闭包。
功能与设计目的：并排呈现时间选择器、添加规则按钮。
输入参数：读取 time、port、daily、device、schedule。
返回值与错误：ViewBuilder 内容。
实现流程：DatePicker 绑定 time；Button 将 port=0 转成 nil 后调用 schedule.add。
调用关系：父 VStack；直接被调者：schedule.add 及 Button action。
状态与副作用：时间选择写本地绑定；按钮添加规则。
并发及生命周期：SwiftUI 构建，action 在点击时同步调用。
边界条件：port 0 表示全部口。
算法及性能：固定节点数。
需求及验证证据：未关联需求；无直接测试；本轮未执行测试或构建。
父实现体：ClockScheduleView.body.closure@VStack；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)。
语法位置：第二个 HStack；源码定位 L228–L232。
触发条件：SwiftUI 结果构建器。
捕获值：schedule、device、port、daily、time。
输入输出与状态变化：无参数；返回视图；用户点击调用 add。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-closure-button-schedu-closure-sig1"></a>
### <code>ClockScheduleView.body.closure@HStack#2.closure@Button-add</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack.closure@button-schedu#closure#closure()#callsite#Button("添加规则") { schedu
完整签名：`closure()`；源码闭包类型：`() -> Void`；起止行：231–231；访问级别：internal；所属类型/上下文：第二个 HStack。
功能与设计目的：把当前选择提交为新规则。
输入参数：无；捕获 schedule、device、port、daily、time。
返回值与错误：Void；不抛错。
实现流程：调用 schedule.add；port=0 传 nil，否则传当前 port。
调用关系：父 HStack；直接被调者 ClockSchedule.add。
状态与副作用：可能新增规则、保存配置并安排 Timer。
并发及生命周期：SwiftUI Button action，点击时执行。
边界条件：端口 sentinel 0 转为 nil。
算法及性能：O(1) 转发，后续保存随规则数增长。
需求及验证证据：未关联需求；无直接测试；本轮未执行测试或构建。
父实现体：ClockScheduleView.body.closure@HStack#2；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack#closure#closure()#callsite#HStack#occurrence#2。
语法位置：`Button("添加规则")`；源码定位 L231。
触发条件：用户点击按钮。
捕获值：schedule、device、port、daily、time。
输入输出与状态变化：无参数，返回 Void；调用 schedule.add 修改规则及调度状态。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-foreach-schedule-rules-filter-0-device-device-closure-sig1"></a>
### <code>ClockScheduleView.body.closure@ForEach-current-device-rule</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@foreach-schedule-rules-filter-0-device-device#closure#closure(rule)#callsite#ForEach(schedule.rules.filter { $0.device == device })
完整签名：`closure(rule)`；源码闭包类型：`(ClockRule) -> some View`；起止行：233–255；访问级别：internal；所属类型/上下文：ClockScheduleView.body 的 VStack。
功能与设计目的：为当前设备每条时钟规则显示时间、目标、状态及移除按钮。
输入参数：ClockRule。
返回值与错误：每条规则的 ViewBuilder 内容。
实现流程：先按 device 筛选；行内显示 repeat/time/target；按 next、running、pendingSince、lastDue/outcome 选择状态；按钮标签按 next/running 决定移除或取消。
调用关系：直接调用者 VStack 闭包；被调者 HStack 行闭包、filter 闭包。
状态与副作用：只读 schedule/rule；移除操作由嵌套按钮提交。
并发及生命周期：SwiftUI ForEach 按匹配规则构建视图。
边界条件：不同设备规则不显示；各状态分支按源码顺序互斥。
算法及性能：筛选 O(r)，每条显示 O(1)。
需求及验证证据：未关联需求；无直接测试；本轮未执行测试或构建。
父实现体：ClockScheduleView.body.closure@VStack；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)。
语法位置：`ForEach(schedule.rules.filter { $0.device == device })`；源码定位 L233–L255。
触发条件：SwiftUI 对筛选后的每条规则构建内容。
捕获值：device、schedule。
输入输出与状态变化：输入 ClockRule；返回行视图；嵌套按钮可调用 schedule.remove。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-foreach-schedule-rules-filter-closure-sig1"></a>
### <code>ClockScheduleView.closure@ForEach-rules-filter</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@foreach-schedule-rules-filter#closure#closure($0)#callsite#ForEach(schedule.rules.filter
完整签名：`closure($0)`；源码闭包类型：`(ClockRule) -> Bool`；起止行：233–233；访问级别：internal；所属类型/上下文：ClockScheduleView。
功能与设计目的：仅保留属于当前 device 的 schedule 规则。
输入参数：ClockRule。
返回值与错误：Bool；rule.device 与 device 相同时为 true。
实现流程：比较规则设备 ID。
调用关系：直接被调者：外层 ForEach 的数据筛选表达式；CSV 未给出唯一 Swift 实现体 caller ID。
状态与副作用：无写入。
并发及生命周期：Swift Array.filter 同步逐项调用。
边界条件：device 字符串按精确相等比较。
算法及性能：O(r) 时间，筛选结果 O(r)。
需求及验证证据：未关联需求；无直接测试；本轮未执行测试或构建。
父实现体：ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)</code>。
语法位置：`schedule.rules.filter`；源码定位 L233。
触发条件：SwiftUI ForEach 求值数据集合时。
捕获值：device。
输入输出与状态变化：输入 ClockRule；返回设备匹配判定；无状态变化。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-foreach-schedule-rules-filter-0-device-device-closure-hstack-alignment-top-closure-sig1"></a>
### <code>ClockScheduleView.body.closure@ForEach-rule.closure@HStack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@foreach-schedule-rules-filter-0-device-device.closure@hstack-alignment-top#closure#closure()#callsite#HStack(alignment: .top)
完整签名：`closure()`；源码闭包类型：ViewBuilder；起止行：235–254；访问级别：internal；所属类型/上下文：ForEach 规则行。
功能与设计目的：并排显示规则详情和移除/取消按钮。
输入参数：读取外层 rule、schedule。
返回值与错误：ViewBuilder 内容。
实现流程：左列展示 daily/time/target 和条件状态；Spacer 分隔；右列按钮调用 schedule.remove(rule.id)。
调用关系：父规则 ForEach 闭包；直接被调者 VStack、按钮 action 和 schedule.remove。
状态与副作用：读取规则和 running；按钮触发规则移除。
并发及生命周期：SwiftUI 构建规则行。
边界条件：状态标签依源码中的 if/else if 优先顺序显示。
算法及性能：固定节点数，随规则数重复构建。
需求及验证证据：未关联需求；无直接测试；本轮未执行测试或构建。
父实现体：ClockScheduleView.body.closure@ForEach-current-device-rule；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@foreach-schedule-rules-filter-0-device-device#closure#closure(rule)#callsite#ForEach(schedule.rules.filter { $0.device == device })。
语法位置：`HStack(alignment: .top)`；源码定位 L235–L254。
触发条件：ForEach 构建匹配规则时。
捕获值：rule、schedule。
输入输出与状态变化：无显式参数；返回规则行；移除按钮可变更 schedule。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-foreach-schedule-rules-filter-0-device-device-closure-hstack-alignment-top-closure-vstack-alignment-leading-spacing-4-closure-sig1"></a>
### <code>ClockScheduleView.body.closure@ForEach-rule.closure@HStack.closure@VStack-details</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@foreach-schedule-rules-filter-0-device-device.closure@hstack-alignment-top.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)
完整签名：`closure()`；源码闭包类型：ViewBuilder；起止行：236–249；访问级别：internal；所属类型/上下文：规则行 HStack。
功能与设计目的：显示规则摘要及其下次/执行状态。
输入参数：读取 rule、schedule。
返回值与错误：ViewBuilder 内容。
实现流程：显示重复类型、时刻和目标；依次检查 next 且未 pending、running、pending、lastDue+outcome，决定附加状态文案。
调用关系：父规则行 HStack；调用 ClockRule.time/target 及日期格式化。
状态与副作用：只读。
并发及生命周期：SwiftUI 视图构建。
边界条件：优先显示 next；执行中/等待/历史结果分支互斥。
算法及性能：O(1) 条件分支和文本构建。
需求及验证证据：未关联需求；无直接测试；本轮未执行测试或构建。
父实现体：ClockScheduleView.body.closure@ForEach-rule.closure@HStack；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@foreach-schedule-rules-filter-0-device-device.closure@hstack-alignment-top#closure#closure()#callsite#HStack(alignment: .top)。
语法位置：规则详情 VStack；源码定位 L236–L249。
触发条件：每条规则行构建时。
捕获值：rule、schedule。
输入输出与状态变化：无显式参数；返回状态视图；无写入。

<a id="sym-clockschedule-clockscheduleview-body-closure-vstack-alignment-leading-spacing-12-closure-foreach-schedule-rules-filter-0-device-device-closure-hstack-alignment-top-closure-button-rule-next-nil-schedule-running-contains-rule-id-closure-sig1"></a>
### <code>ClockScheduleView.body.closure@ForEach-rule.closure@HStack.closure@Button-remove</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@foreach-schedule-rules-filter-0-device-device.closure@hstack-alignment-top.closure@button-rule-next-nil-schedule-running-contains-rule-id#closure#closure()#callsite#Button(rule.next == nil && !schedule.running.contains(rule.id) ? "移除" : "取消") {
完整签名：`closure()`；源码闭包类型：`() -> Void`；起止行：251–253；访问级别：internal；所属类型/上下文：规则行 HStack。
功能与设计目的：删除或取消该规则。
输入参数：无；捕获 schedule、rule.id。
返回值与错误：Void；不抛错。
实现流程：调用 schedule.remove(rule.id)。
调用关系：直接调用者规则行 HStack；直接被调者 ClockSchedule.remove(_:)，完整 Symbol_ID 见该条目。
状态与副作用：触发保存、取消对应任务、更新 running 并重排。
并发及生命周期：SwiftUI 按钮 action 在用户点击时调用。
边界条件：按钮标题在 next=nil 且未 running 时为“移除”，否则为“取消”；动作都调用同一 remove。
算法及性能：O(1) 转发；规则筛选/保存随规则数增长。
需求及验证证据：未关联需求；无直接测试；本轮未执行测试或构建。
父实现体：ClockScheduleView.body.closure@ForEach-rule.closure@HStack；父 Symbol_ID：src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@foreach-schedule-rules-filter-0-device-device.closure@hstack-alignment-top#closure#closure()#callsite#HStack(alignment: .top)。
语法位置：按钮 action；源码定位 L251–L253。
触发条件：用户激活按钮。
捕获值：schedule、rule.id。
输入输出与状态变化：无显式输入；返回 Void；schedule.remove 更新对应规则。
