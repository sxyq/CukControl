# DeviceSettings.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`
源码路径：`src/macos/Sources/CuktechCore/Device/DeviceSettings.swift`  
需求 R-08 设置、R-09 倒计时、R-05 协商读数。DeviceSession.reloadSettings 填充值，SettingsWindow 读取；全页为同步值计算，无 Actor/I/O。测试文件：`src/macos/Tests/CuktechCoreTests/DeviceSettingsTests.swift`。

## 类型与属性

| 类型 | 全部属性/常量 | 语义 |
| --- | --- | --- |
| `ScreenTimeout` | raw: oneMinute=5, fiveMinutes=1, tenMinutes=2, thirtyMinutes=3, always=4；`label`、`hint` | PIID 6 原始值与文案 |
| `ProtocolCap` | cases pd/pps/ufcs/scp；`label`、`available(onPort:)`、`bit(port:)` | PIID 21 支持能力与偏移 |
| `Negotiation` | `code:Int`、`watts:Int`、`isEmpty`、`text`、`split` | 协商码与 W 功率 |
| `ChargeProtocol` | `name(_ code:)` | 协议码名称 |
| `CountdownOption` | `all=[0,15,30,60,120,240]`、`label(_ minutes:)` | 分钟选项 |
| `DeviceSettings` | `screenTimeout:Int?`、`idleScreenOff:Bool?`、`screenLock:Bool?`、`usbALowCurrent:Bool?`、`language:Int?`、`protocolFlags:UInt32?`、`countdowns:[Int?]` 四项、`negotiations:[Negotiation?]` 四项、`at:Date`；`loadedCount`、`protocolOn`、`screenTimeoutCase`、`languageName` | 设备读取项以 nil 表示未读；倒计时单位分钟，at 为读取时刻 |

## 实现体

<a id="sym-devicesettings-screentimeout-label-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#ScreenTimeout.label#getter#public var label: String { get }`
### ScreenTimeout.label（getter）
**完整签名：** `public var label: String { get }`
**所属类型：** `ScreenTimeout`
**起止行：** 14–22
**访问级别：** public
**功能与设计目的：** 返回息屏选项短标签。
**输入参数：** 当前 enum case。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 1/5/10/30 分或常亮文字；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 按 case 分支返回对应文本。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读，无 Actor。
**边界条件：** rawValue 映射顺序与名称不一致，以 case 为准。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-screentimeout-hint-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#ScreenTimeout.hint#getter#public var hint: String { get }`
### ScreenTimeout.hint（getter）
**完整签名：** `public var hint: String { get }`
**所属类型：** `ScreenTimeout`
**起止行：** 25–30
**访问级别：** public
**功能与设计目的：** 提供熄屏行为提示。
**输入参数：** 当前 enum case。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 常亮给固定风险提示；其他 case 拼 label 与时长说明。；CSV 返回语义：Void (implicit)
**实现流程：** 对 always 特判；其余用 label 插值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配字符串。
**并发及生命周期：** 同步纯读。
**边界条件：** always 与其它 case 文案不同。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-protocolcap-label-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#ProtocolCap.label#getter#public var label: String { get }`
### ProtocolCap.label（getter）
**完整签名：** `public var label: String { get }`
**所属类型：** `ProtocolCap`
**起止行：** 47–54
**访问级别：** public
**功能与设计目的：** 把能力 enum 映射为 UI 名称。
**输入参数：** 当前 case。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** PD/PPS/UFCS/SCP。；CSV 返回语义：Void (implicit)
**实现流程：** switch case 返回字符串。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 覆盖四个 enum case。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-protocolcap-available-onport-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#ProtocolCap.available(onPort:)#method#public static func available(onPort port: Int) -> [ProtocolCap]`
### ProtocolCap.available(onPort:)（method）
**完整签名：** `public static func available(onPort port: Int) -> [ProtocolCap]`
**所属类型：** `ProtocolCap`
**起止行：** 57–63
**访问级别：** public
**功能与设计目的：** 返回端口支持的协议能力集合。
**输入参数：** port：1-based 端口号。；CSV 参数：onPort port: Int
**返回值与错误：** 1/2 为 PD/PPS/UFCS，3/4 为 UFCS/SCP，其他空数组；不抛错。；CSV 返回语义：[ProtocolCap]
**实现流程：** switch port 返回静态数组。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection#getter#private var powerSection: some View { get }；src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section#closure#closure()#callsite#section("供电") {；src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self#closure#closure(port)#callsite#ForEach(1...4, id: \.self)；src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 返回数组值。
**并发及生命周期：** 同步纯函数。
**边界条件：** 端口索引不是 1…4 时返回空。
**算法及性能：** 有限 switch，O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/DeviceSettingsTests.swift::DeviceSettingsTests::testAvailableCapsPerPort::func testAvailableCapsPerPort()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-protocolcap-bit-port-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#ProtocolCap.bit(port:)#method#public func bit(port: Int) -> UInt32?`
### ProtocolCap.bit(port:)（method）
**完整签名：** `public func bit(port: Int) -> UInt32?`
**所属类型：** `ProtocolCap`
**起止行：** 66–80
**访问级别：** public
**功能与设计目的：** 求 PIID 21 协议能力位偏移。
**输入参数：** port 1…4 与 ProtocolCap。；CSV 参数：port: Int
**返回值与错误：** 支持组合返回 bit；其他 nil。；CSV 返回语义：UInt32?
**实现流程：** 按 (port,self) 枚举组合映射 0/1/2、8/9/10、16/17、24/25。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯函数。
**边界条件：** 仅表内组合支持；保留位未映为能力 case。
**算法及性能：** 有限 switch，O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/DeviceSettingsTests.swift::DeviceSettingsTests::testProtocolCapBitsMatchProtocolDoc::func testProtocolCapBitsMatchProtocolDoc()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-negotiation-init-code-watts-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#Negotiation.init(code:watts:)#initializer#public init(code: Int, watts: Int)`
### Negotiation.init(code:watts:)（initializer）
**完整签名：** `public init(code: Int, watts: Int)`
**所属类型：** `Negotiation`
**起止行：** 94–97
**访问级别：** public
**功能与设计目的：** 保存设备协商协议码与瓦数。
**输入参数：** code、watts。；CSV 参数：code: Int, watts: Int
**返回值与错误：** Negotiation；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 逐字段赋值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 仅建值。
**并发及生命周期：** 同步值类型。
**边界条件：** 不检查负数或码范围。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-negotiation-isempty-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#Negotiation.isEmpty#getter#public var isEmpty: Bool { get }`
### Negotiation.isEmpty（getter）
**完整签名：** `public var isEmpty: Bool { get }`
**所属类型：** `Negotiation`
**起止行：** 99–99
**访问级别：** public
**功能与设计目的：** 判断协议与功率是否均为空。
**输入参数：** 读取 code/watts。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 两者同时为 0 返回 true。；CSV 返回语义：Void (implicit)
**实现流程：** 布尔比较。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 一项非零即 false。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-negotiation-text-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#Negotiation.text#getter#public var text: String { get }`
### Negotiation.text（getter）
**完整签名：** `public var text: String { get }`
**所属类型：** `Negotiation`
**起止行：** 102–106
**访问级别：** public
**功能与设计目的：** 显示协议名与功率。
**输入参数：** code、watts。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** code=0 为破折号；否则名称，watts>0 时附 W。；CSV 返回语义：Void (implicit)
**实现流程：** 调用 ChargeProtocol.name；按 watts 决定是否拼数值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#ChargeProtocol.name(_:)#method#public static func name(_ code: Int) -> String
**状态与副作用：** 分配字符串。
**并发及生命周期：** 同步纯读。
**边界条件：** 功率为 0 时仅名称。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-negotiation-split-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#Negotiation.split(_:)#method#public static func split(_ v: UInt32) -> (high: Negotiation, low: Negotiation)`
### Negotiation.split(_:)（method）
**完整签名：** `public static func split(_ v: UInt32) -> (high: Negotiation, low: Negotiation)`
**所属类型：** `Negotiation`
**起止行：** 109–117
**访问级别：** public
**功能与设计目的：** 拆解两路协议码与功率字节。
**输入参数：** v：PIID 17/18 的 u32。；CSV 参数：_ v: UInt32) -> (high: Negotiation, low: Negotiation
**返回值与错误：** 高低两份 Negotiation；不抛错，255 W 码转 0。；CSV 返回语义：(high: Negotiation, low: Negotiation)
**实现流程：** 右移/掩码取高协议、高功率、低协议、低功率，再分别初始化。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings()#method#public func reloadSettings() async -> DeviceSettings；src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reloadSettings().closure@let-loaded-devicesettings-try-await-withtransactionlock-urgent-true#closure#closure()#callsite#let loaded: DeviceSettings? = try? await withTransactionLock(urgent: true)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 创建两值。
**并发及生命周期：** 同步。
**边界条件：** 字节布局固定；无长度错误，因为输入已是 UInt32。
**算法及性能：** 常数次位运算。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/DeviceSettingsTests.swift::DeviceSettingsTests::testNegotiationSplit::func testNegotiationSplit()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-chargeprotocol-name-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#ChargeProtocol.name(_:)#method#public static func name(_ code: Int) -> String`
### ChargeProtocol.name(_:)（method）
**完整签名：** `public static func name(_ code: Int) -> String`
**所属类型：** `ChargeProtocol`
**起止行：** 122–139
**访问级别：** public
**功能与设计目的：** 把协议码映射成可读名称。
**输入参数：** code：米家或 C3/A 原始协议码。；CSV 参数：_ code: Int
**返回值与错误：** 已知映射名；未知返回 0x 两位 hex。；CSV 返回语义：String
**实现流程：** switch 匹配 0…10 与 0x60/0x70/0x80，default 格式化。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#Negotiation.text#getter#public var text: String { get }；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配文本。
**并发及生命周期：** 同步。
**边界条件：** 原始码只兼容指定三值；其它保持 hex。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/DeviceSettingsTests.swift::DeviceSettingsTests::testProtocolNames::func testProtocolNames()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-countdownoption-label-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#CountdownOption.label(_:)#method#public static func label(_ minutes: Int) -> String`
### CountdownOption.label(_:)（method）
**完整签名：** `public static func label(_ minutes: Int) -> String`
**所属类型：** `CountdownOption`
**起止行：** 146–154
**访问级别：** public
**功能与设计目的：** 显示倒计时分钟选项。
**输入参数：** minutes：分钟。；CSV 参数：_ minutes: Int
**返回值与错误：** 0/60/120/240 为关闭/1/2/4 小时，其他为分钟文本。；CSV 返回语义：String
**实现流程：** switch 处理固定项，否则插值。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.popUpCountdown(port:current:)#method#private func popUpCountdown(port: Int, current: Int?)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配字符串。
**并发及生命周期：** 同步。
**边界条件：** 接受任意整数，不作限幅。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/DeviceSettingsTests.swift::DeviceSettingsTests::testCountdownLabels::func testCountdownLabels()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-devicesettings-init-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#DeviceSettings.init()#initializer#public init()`
### DeviceSettings.init()（initializer）
**完整签名：** `public init()`
**所属类型：** `DeviceSettings`
**起止行：** 173–173
**访问级别：** public
**功能与设计目的：** 建立未读取设置模型。
**输入参数：** 无显式参数。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 可选字段 nil；倒计时/协商数组四项，at distantPast。；CSV 返回语义：Void (implicit)
**实现流程：** 使用属性默认值。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#DeviceSettings.screenTimeoutCase#getter#public var screenTimeoutCase: ScreenTimeout? { get }；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 初始化值。
**并发及生命周期：** 同步值类型、Sendable。
**边界条件：** 未知设置维持 nil，不当作关闭。
**算法及性能：** 固定规模，O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-devicesettings-loadedcount-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#DeviceSettings.loadedCount#getter#public var loadedCount: Int { get }`
### DeviceSettings.loadedCount（getter）
**完整签名：** `public var loadedCount: Int { get }`
**所属类型：** `DeviceSettings`
**起止行：** 176–186
**访问级别：** public
**功能与设计目的：** 统计已从设备读取的设置项数量。
**输入参数：** 读取标量字段和 countdowns。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 返回六个非 nil 标量加非 nil 倒计时数；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 逐项累加；以 filter 数组项。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#DeviceSettings.loadedCount.closure@n-countdowns-filter#closure#closure($0)#callsite#n += countdowns.filter
**状态与副作用：** 创建 filter 临时数组。
**并发及生命周期：** 同步纯读。
**边界条件：** false 也算已读取；negotiations 与 at 不计数。
**算法及性能：** O(6+n)，n=4。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-devicesettings-loadedcount-closure-n-countdowns-filter-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#DeviceSettings.loadedCount.closure@n-countdowns-filter#closure#closure($0)#callsite#n += countdowns.filter`
### DeviceSettings.loadedCount.closure@n-countdowns-filter（closure）
**完整签名：** `closure($0)`
**所属类型：** `DeviceSettings.loadedCount`
**起止行：** 184–184
**访问级别：** public
**功能与设计目的：** 筛出已有倒计时读数。
**输入参数：** 一个 Int?。；CSV 参数：$0
**返回值与错误：** 非 nil 为 true。；CSV 返回语义：Void (implicit)
**实现流程：** 检查 $0 != nil。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#DeviceSettings.loadedCount#getter#public var loadedCount: Int { get }；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 生成筛选数组后计数。
**并发及生命周期：** 同步不逃逸。
**边界条件：** nil 不计，0 计为已加载。
**算法及性能：** O(n)，n=4。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#DeviceSettings.loadedCount#getter#public var loadedCount: Int { get }`
**语法位置：** countdowns.filter(non-nil)#1
**触发条件：** 读取 loadedCount 时处理 countdowns。
**捕获值：** 无。
**闭包输入输出：** Int? -> Bool。
**闭包状态变化：** 无。

<a id="sym-devicesettings-devicesettings-protocolon-port-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#DeviceSettings.protocolOn(_:port:)#method#public func protocolOn(_ cap: ProtocolCap, port: Int) -> Bool?`
### DeviceSettings.protocolOn(_:port:)（method）
**完整签名：** `public func protocolOn(_ cap: ProtocolCap, port: Int) -> Bool?`
**所属类型：** `DeviceSettings`
**起止行：** 189–192
**访问级别：** public
**功能与设计目的：** 读取 PIID 21 中指定能力位状态。
**输入参数：** cap 与 1-based port。；CSV 参数：_ cap: ProtocolCap, port: Int
**返回值与错误：** 未读取 flags 或不支持组合返回 nil；否则返回 bit 是否置位。；CSV 返回语义：Bool?
**实现流程：** guard 取 flags/bit；执行 UInt32 左移与 AND。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 缺 flags 与不支持的 port 都是 nil，不视为 false。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/DeviceSettingsTests.swift::DeviceSettingsTests::testProtocolOnReadsFlags::func testProtocolOnReadsFlags()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-devicesettings-screentimeoutcase-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#DeviceSettings.screenTimeoutCase#getter#public var screenTimeoutCase: ScreenTimeout? { get }`
### DeviceSettings.screenTimeoutCase（getter）
**完整签名：** `public var screenTimeoutCase: ScreenTimeout? { get }`
**所属类型：** `DeviceSettings`
**起止行：** 194–196
**访问级别：** public
**功能与设计目的：** 把原始息屏值映射为枚举。
**输入参数：** screenTimeout 可选整数。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 合法 enum case 或 nil。；CSV 返回语义：Void (implicit)
**实现流程：** 对可选值 flatMap ScreenTimeout.init(rawValue:)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#DeviceSettings.init()#initializer#public init()
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 未知整数保留为 nil。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-devicesettings-devicesettings-languagename-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#DeviceSettings.languageName#getter#public var languageName: String { get }`
### DeviceSettings.languageName（getter）
**完整签名：** `public var languageName: String { get }`
**所属类型：** `DeviceSettings`
**起止行：** 198–204
**访问级别：** public
**功能与设计目的：** 把语言设备码转显示名。
**输入参数：** language 可选整数。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 0 English，1 中文，其余破折号。；CSV 返回语义：Void (implicit)
**实现流程：** switch optional。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** nil 与未知码共用破折号。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。



