# Models.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`
源码路径：`src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift`  
需求 R-05 实时读数、R-06 端口状态、R-07 模式展示。DeviceSession 与 TrayDevices 更新快照，SwiftUI 视图读取属性；纯值计算，无 Actor、网络或文件 I/O。

## 类型与属性

| 类型 | 全部属性/常量 | 含义 |
| --- | --- | --- |
| `RGB` | `r,g,b: Double` | sRGB 0…1 分量 |
| `WattStyle` | `dim,ok,warn,bad,cool: RGB` | 五种静态色值 |
| `SceneMode` | `all: [(value:Int,name:String,hint:String)]` | 模式 1…4 及名称/提示 |
| `PortSlot` | `index:Int`、`zeroBasedIndex:Int`、`enabled,hasData,idle:Bool`、`voltage,current,watts:Double`、`state,code:UInt8`、`sampledAt:Date?` | 端口位置、开关、读数与上次真实应答时间 |
| `DeviceSnapshot` | `connected:Bool`、`status:String`、`error:String?`、`firmware:String?`、`portSwitch,sceneMode:Int`、`ports:[PortSlot]`、`at:Date` | 完整设备快照 |
| `DeviceSnapshot` 静态值 | `c3PortIndex=3`、`aPortIndex=4`、`mergedPairName="C3+A"`、`mergedPassengerText="并入 C3+A"` | 共用通道展示常量 |

## 实现体

<a id="sym-models-rgb-init-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#RGB.init(_:_:_:)#initializer#public init(_ r: Int, _ g: Int, _ b: Int)`
### RGB.init(_:_:_:)（initializer）
**完整签名：** `public init(_ r: Int, _ g: Int, _ b: Int)`
**所属类型：** `RGB`
**起止行：** 9–13
**访问级别：** public
**功能与设计目的：** 建立归一化 sRGB 值。
**输入参数：** 整数 r/g/b，预期 0…255。；CSV 参数：_ r: Int, _ g: Int, _ b: Int
**返回值与错误：** RGB；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 各分量转 Double 并除以 255。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只建值。
**并发及生命周期：** 同步值类型、无 Actor、Sendable。
**边界条件：** 超界值不夹限。
**算法及性能：** O(1) 时间/空间。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-wattstyle-port-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#WattStyle.port(_:)#method#public static func port(_ w: Double) -> RGB`
### WattStyle.port(_:)（method）
**完整签名：** `public static func port(_ w: Double) -> RGB`
**所属类型：** `WattStyle`
**起止行：** 25–31
**访问级别：** public
**功能与设计目的：** 将单口功率映射到状态色。
**输入参数：** w：功率 W。；CSV 参数：_ w: Double
**返回值与错误：** RGB；不抛错。；CSV 返回语义：RGB
**实现流程：** 阈值依序 80、40、20、0.05 W 返回红、黄、绿、蓝、灰。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯函数。
**边界条件：** 比较边界为 >=80/40/20、>0.05；其余灰。
**算法及性能：** 固定 4 次比较，O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testWattBuckets::func testWattBuckets()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-wattstyle-total-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#WattStyle.total(_:)#method#public static func total(_ w: Double) -> RGB`
### WattStyle.total(_:)（method）
**完整签名：** `public static func total(_ w: Double) -> RGB`
**所属类型：** `WattStyle`
**起止行：** 34–40
**访问级别：** public
**功能与设计目的：** 将总功率映射到全局状态色。
**输入参数：** w：总功率 W。；CSV 参数：_ w: Double
**返回值与错误：** RGB；不抛错。；CSV 返回语义：RGB
**实现流程：** 按 100、60、20、0.05 W 依序选择红、黄、绿、蓝、灰。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalColor#getter#public var totalColor: RGB { get }；src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:)#method#func updateTitle(force: Bool = false)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯函数。
**边界条件：** >=100/60/20、>0.05；其余灰。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testTotalBuckets::func testTotalBuckets()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-wattstyle-format-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#WattStyle.format(_:)#method#public static func format(_ w: Double) -> String`
### WattStyle.format(_:)（method）
**完整签名：** `public static func format(_ w: Double) -> String`
**所属类型：** `WattStyle`
**起止行：** 43–45
**访问级别：** public
**功能与设计目的：** 格式化功率数字但不加单位。
**输入参数：** w：功率 W。；CSV 参数：_ w: Double
**返回值与错误：** String；不抛错。；CSV 返回语义：String
**实现流程：** 100 W 起格式零位小数；其余一位小数。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#WattStyle.text(_:)#method#public static func text(_ w: Double) -> String；src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerScreen.values(for:)#method#static func values(for snapshot: DeviceSnapshot) -> [String]；src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.powerReadout#getter#private var powerReadout: some View { get }；src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.powerReadout.closure@hstack-alignment-firsttextbaseline-spacing-7#closure#closure()#callsite#HStack(alignment: .firstTextBaseline, spacing: 7)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配字符串。
**并发及生命周期：** 同步。
**边界条件：** 阈值为 w>=100。
**算法及性能：** O(1) 格式化。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-wattstyle-text-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#WattStyle.text(_:)#method#public static func text(_ w: Double) -> String`
### WattStyle.text(_:)（method）
**完整签名：** `public static func text(_ w: Double) -> String`
**所属类型：** `WattStyle`
**起止行：** 47–47
**访问级别：** public
**功能与设计目的：** 功率数字附 W 单位。
**输入参数：** w：功率 W。；CSV 参数：_ w: Double
**返回值与错误：** String；不抛错。；CSV 返回语义：String
**实现流程：** 调用 format，再拼接 W。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.rowWattsText(_:)#method#public func rowWattsText(_ slot: PortSlot) -> String；src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalText#getter#public var totalText: String { get }；src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:)#method#func updateTitle(force: Bool = false)；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#WattStyle.format(_:)#method#public static func format(_ w: Double) -> String
**状态与副作用：** 分配字符串。
**并发及生命周期：** 同步。
**边界条件：** 沿用 format 的 100 W 阈值。
**算法及性能：** O(1) 格式化。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testWattTextFormat::func testWattTextFormat()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-scenemode-name-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.name(_:)#method#public static func name(_ value: Int) -> String`
### SceneMode.name(_:)（method）
**完整签名：** `public static func name(_ value: Int) -> String`
**所属类型：** `SceneMode`
**起止行：** 59–62
**访问级别：** public
**功能与设计目的：** 把模式码转为界面名称。
**输入参数：** value：设备模式码。；CSV 参数：_ value: Int
**返回值与错误：** 匹配名称；0 为“未读取”；未知值为“模式 n”。；CSV 返回语义：String
**实现流程：** 先处理 0，再在 all 找首个相同 value，否则拼未知文案。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.sceneName#getter#public var sceneName: String { get }；src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body#getter#var body: some View { get }；src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: 16)；src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16.closure@hstack-spacing-9#closure#closure()#callsite#HStack(spacing: 9)；src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry#getter#private var modeEntry: some View { get }；src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label#closure#closure()#callsite#Button { changeScene(to: selectingMode ? .monitor : .mode) } label:；src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.name(_:).closure@return-all-first#closure#closure($0)#callsite#return all.first
**状态与副作用：** 无。
**并发及生命周期：** 同步。
**边界条件：** 只识别 all 中列出的 1…4 与 0 特例。
**算法及性能：** 最多 4 项线性查找。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testSceneNames::func testSceneNames()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-scenemode-name-closure-return-all-first-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.name(_:).closure@return-all-first#closure#closure($0)#callsite#return all.first`
### SceneMode.name(_:).closure@return-all-first（closure）
**完整签名：** `closure($0)`
**所属类型：** `SceneMode.name(_:)`
**起止行：** 61–61
**访问级别：** public
**功能与设计目的：** 为模式名查找匹配元素。
**输入参数：** 模式 tuple；捕获 value。；CSV 参数：$0
**返回值与错误：** Bool。；CSV 返回语义：Void (implicit)
**实现流程：** 比较元素 value 与入参。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.name(_:)#method#public static func name(_ value: Int) -> String；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无状态变化。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 依赖 all 中原始枚举项。
**算法及性能：** 每项 O(1)，总 O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.name(_:)#method#public static func name(_ value: Int) -> String`
**语法位置：** all.first(where: value equals input)#1
**触发条件：** 调用 name(value)，且 value 非 0。
**捕获值：** value。
**闭包输入输出：** 模式 tuple -> Bool。
**闭包状态变化：** 无。

<a id="sym-models-scenemode-hint-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.hint(_:)#method#public static func hint(_ value: Int) -> String`
### SceneMode.hint(_:)（method）
**完整签名：** `public static func hint(_ value: Int) -> String`
**所属类型：** `SceneMode`
**起止行：** 64–66
**访问级别：** public
**功能与设计目的：** 读取模式辅助说明。
**输入参数：** value：模式码。；CSV 参数：_ value: Int
**返回值与错误：** 匹配 hint；未知码为空串；不抛错。；CSV 返回语义：String
**实现流程：** 在 all 里取首个同码项的 hint，否则空串。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.hint(_:).closure@all-first#closure#closure($0)#callsite#all.first
**状态与副作用：** 无。
**并发及生命周期：** 同步。
**边界条件：** all 未匹配时空串。
**算法及性能：** 最多 4 项线性查找。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-scenemode-hint-closure-all-first-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.hint(_:).closure@all-first#closure#closure($0)#callsite#all.first`
### SceneMode.hint(_:).closure@all-first（closure）
**完整签名：** `closure($0)`
**所属类型：** `SceneMode.hint(_:)`
**起止行：** 65–65
**访问级别：** public
**功能与设计目的：** 为模式提示查找匹配项。
**输入参数：** 模式 tuple；捕获 value。；CSV 参数：$0
**返回值与错误：** Bool。；CSV 返回语义：Void (implicit)
**实现流程：** 比较元素 value。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.hint(_:)#method#public static func hint(_ value: Int) -> String；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无状态变化。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 精确模式码匹配。
**算法及性能：** O(n) 查找。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.hint(_:)#method#public static func hint(_ value: Int) -> String`
**语法位置：** all.first(where: value equals input)#1
**触发条件：** 调用 hint(value)。
**捕获值：** value。
**闭包输入输出：** 模式 tuple -> Bool。
**闭包状态变化：** 无。

<a id="sym-models-portslot-zerobasedindex-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#PortSlot.zeroBasedIndex#getter#public var zeroBasedIndex: Int { get }`
### PortSlot.zeroBasedIndex（getter）
**完整签名：** `public var zeroBasedIndex: Int { get }`
**所属类型：** `PortSlot`
**起止行：** 73–73
**访问级别：** public
**功能与设计目的：** 把端口 1-based 索引转为 0-based。
**输入参数：** 无；读取 index。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** index-1；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 直接减一。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 不校验端口索引。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-portslot-init-index-enabled-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#PortSlot.init(index:enabled:)#initializer#public init(index: Int, enabled: Bool = true)`
### PortSlot.init(index:enabled:)（initializer）
**完整签名：** `public init(index: Int, enabled: Bool = true)`
**所属类型：** `PortSlot`
**起止行：** 85–95
**访问级别：** public
**功能与设计目的：** 建立未读取端口状态。
**输入参数：** index；enabled 默认 true。；CSV 参数：index: Int, enabled: Bool = true
**返回值与错误：** PortSlot；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 保存 index/enabled；hasData=false、idle=true，V/A/W/state/code=0，sampledAt=nil。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只初始化值。
**并发及生命周期：** 同步值类型，无 Actor，Sendable。
**边界条件：** 未验证 index 范围。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-portslot-name-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#PortSlot.name#getter#public var name: String { get }`
### PortSlot.name（getter）
**完整签名：** `public var name: String { get }`
**所属类型：** `PortSlot`
**起止行：** 97–97
**访问级别：** public
**功能与设计目的：** 提供端口展示名。
**输入参数：** 读取 index。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** C1/C2/C3/A 字符串；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 调用 PortData.portName(index)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -> String
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** index 4 为 A，其余 C+index，不夹限。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-portslot-detail-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#PortSlot.detail#getter#public var detail: String { get }`
### PortSlot.detail（getter）
**完整签名：** `public var detail: String { get }`
**所属类型：** `PortSlot`
**起止行：** 100–105
**访问级别：** public
**功能与设计目的：** 生成端口副标题。
**输入参数：** 读取 enabled/hasData/idle/V/A。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 按状态返回断电、无应答、空载或 V·A 文本。；CSV 返回语义：Void (implicit)
**实现流程：** 按 enabled、hasData、idle 顺序分支，最后格式化 V/A。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配字符串。
**并发及生命周期：** 同步纯读。
**边界条件：** 优先级为断电 > 无应答 > 空载 > 读数。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-portslot-apply-at-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#PortSlot.apply(_:at:)#method#public mutating func apply(_ d: PortData, at: Date = Date())`
### PortSlot.apply(_:at:)（method）
**完整签名：** `public mutating func apply(_ d: PortData, at: Date = Date())`
**所属类型：** `PortSlot`
**起止行：** 107–116
**访问级别：** public
**功能与设计目的：** 用端口应答更新快照槽位及采样时刻。
**输入参数：** PortData；at 默认当前 Date。；CSV 参数：_ d: PortData, at: Date = Date()
**返回值与错误：** 无返回值/错误。；CSV 返回语义：Void (implicit)
**实现流程：** 设置已读、idle、V/A/W/state/code 与 sampledAt。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 修改当前值实例。
**并发及生命周期：** 同步值修改，无 Actor。
**边界条件：** 不验证 PortData 数值范围。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testDisabledMergedPortCannotOwnOrContributeItsLastReading::func testDisabledMergedPortCannotOwnOrContributeItsLastReading()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testIdlePortDetail::func testIdlePortDetail()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testIdlePortDoesNotContributeItsLastReading::func testIdlePortDoesNotContributeItsLastReading()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testMergedPairAOwnsWhenC3Idle::func testMergedPairAOwnsWhenC3Idle()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testMergedPairBothWorkingPrefersC3::func testMergedPairBothWorkingPrefersC3()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testMergedPairC3OwnsTheReading::func testMergedPairC3OwnsTheReading()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testMissingPortReadingDoesNotShowOrSumStalePower::func testMissingPortReadingDoesNotShowOrSumStalePower()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testNotMergedKeepsOriginalBehavior::func testNotMergedKeepsOriginalBehavior()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testSnapshotSumsTotal::func testSnapshotSumsTotal()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-init-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.init()#initializer#public init()`
### DeviceSnapshot.init()（initializer）
**完整签名：** `public init()`
**所属类型：** `DeviceSnapshot`
**起止行：** 130–130
**访问级别：** public
**功能与设计目的：** 建立默认未连接快照。
**输入参数：** 无显式参数。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** DeviceSnapshot；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 采用属性默认值并建立四个 PortSlot。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配四项数组与 Date。
**并发及生命周期：** 同步值类型，无 Actor，Sendable。
**边界条件：** 默认 status 为未连接。
**算法及性能：** 固定四槽，O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-closure-public-var-ports-portslot-1-4-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.closure@public-var-ports-portslot-1-4-map#closure#closure($0)#callsite#public var ports: [PortSlot] = (1...4).map`
### DeviceSnapshot.closure@public-var-ports-portslot-1-4-map（closure）
**完整签名：** `closure($0)`
**所属类型：** `DeviceSnapshot`
**起止行：** 127–127
**访问级别：** public（所属存储属性 ports 为 public）
**功能与设计目的：** 构造索引 1…4 的默认端口数组。
**输入参数：** 每个 range 整数。；CSV 参数：$0
**返回值与错误：** 对应 PortSlot。；CSV 返回语义：Void (implicit)
**实现流程：** 调用 PortSlot(index:)。
**调用关系：** 直接调用者 Symbol_ID：无函数 Symbol_ID；由 Swift 在 DeviceSnapshot 实例初始化时执行存储属性初始化器；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配四个槽位，不改外部状态。
**并发及生命周期：** 同步、初始化阶段执行。
**边界条件：** 范围固定 1…4。
**算法及性能：** 4 次构造，O(1) 固定规模。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** 未找到父实现体 Symbol_ID；父声明为 `DeviceSnapshot.ports` stored-property initializer
**语法位置：** public var ports: [PortSlot] = (1...4).map
**触发条件：** Swift 初始化 DeviceSnapshot 的 ports 存储属性时。
**捕获值：** 无。
**闭包输入输出：** Int 1…4 → PortSlot(index:).
**闭包状态变化：** 无外部状态变化。

<a id="sym-models-devicesnapshot-isworking-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.isWorking(_:)#method#static func isWorking(_ slot: PortSlot) -> Bool`
### DeviceSnapshot.isWorking(_:)（method）
**完整签名：** `static func isWorking(_ slot: PortSlot) -> Bool`
**所属类型：** `DeviceSnapshot`
**起止行：** 144–146
**访问级别：** internal（未显式声明）
**功能与设计目的：** 判定端口是否应计入当前工作读数。
**输入参数：** slot。；CSV 参数：_ slot: PortSlot
**返回值与错误：** enabled && hasData && !idle。；CSV 返回语义：Bool
**实现流程：** 依序组合三条件。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.mergedOwner#getter#public var mergedOwner: Int { get }；src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalWatts#getter#public var totalWatts: Double { get }；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯函数。
**边界条件：** 任一条件 false 即不工作。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-slot-at-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.slot(at:)#method#private func slot(at portIndex: Int) -> PortSlot?`
### DeviceSnapshot.slot(at:)（method）
**完整签名：** `private func slot(at portIndex: Int) -> PortSlot?`
**所属类型：** `DeviceSnapshot`
**起止行：** 149–151
**访问级别：** private
**功能与设计目的：** 按 1-based 索引查槽，容忍数组重排。
**输入参数：** portIndex。；CSV 参数：at portIndex: Int
**返回值与错误：** 首个匹配槽或 nil；不抛错。；CSV 返回语义：PortSlot?
**实现流程：** 调用 ports.first(where:)。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.mergedOwner#getter#public var mergedOwner: Int { get }；src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.pairMerged#getter#public var pairMerged: Bool { get }；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.slot(at:).closure@ports-first#closure#closure($0)#callsite#ports.first
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 缺索引返回 nil。
**算法及性能：** O(n)，n 为槽数。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testIdlePortDetail::func testIdlePortDetail()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-slot-at-closure-ports-first-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.slot(at:).closure@ports-first#closure#closure($0)#callsite#ports.first`
### DeviceSnapshot.slot(at:).closure@ports-first（closure）
**完整签名：** `closure($0)`
**所属类型：** `DeviceSnapshot.slot(at:)`
**起止行：** 150–150
**访问级别：** private
**功能与设计目的：** 为槽位查找比较索引。
**输入参数：** slot；捕获 portIndex。；CSV 参数：$0
**返回值与错误：** Bool。；CSV 返回语义：Void (implicit)
**实现流程：** slot.index == portIndex。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.slot(at:)#method#private func slot(at portIndex: Int) -> PortSlot?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无状态变化。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 首个匹配即停。
**算法及性能：** 最坏 O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.slot(at:)#method#private func slot(at portIndex: Int) -> PortSlot?`
**语法位置：** ports.first(where: index-match)#1
**触发条件：** slot(at:) 遍历端口数组时。
**捕获值：** portIndex。
**闭包输入输出：** PortSlot -> Bool。
**闭包状态变化：** 无。

<a id="sym-models-devicesnapshot-pairmerged-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.pairMerged#getter#public var pairMerged: Bool { get }`
### DeviceSnapshot.pairMerged（getter）
**完整签名：** `public var pairMerged: Bool { get }`
**所属类型：** `DeviceSnapshot`
**起止行：** 153–159
**访问级别：** public
**功能与设计目的：** 判断 C3/A 是否共享计量通道。
**输入参数：** 读取 C3/A 的 enabled、hasData、state。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 任一有效端口 state=0x11 返回 true。；CSV 返回语义：Void (implicit)
**实现流程：** 分别取槽；检查两侧启用、已读及 state。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.slot(at:)#method#private func slot(at portIndex: Int) -> PortSlot?
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** disabled 或未读不会单独触发合并。
**算法及性能：** 最多 2 次线性查找。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-mergedowner-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.mergedOwner#getter#public var mergedOwner: Int { get }`
### DeviceSnapshot.mergedOwner（getter）
**完整签名：** `public var mergedOwner: Int { get }`
**所属类型：** `DeviceSnapshot`
**起止行：** 162–170
**访问级别：** public
**功能与设计目的：** 选择合并计量值的代表端口。
**输入参数：** 读取 C3/A 工作状态。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** C3 工作优先返回 3；否则 A 工作返回 4；都不工作返回 3。；CSV 返回语义：Void (implicit)
**实现流程：** 顺序检查 C3、A，最后取默认 C3。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.isWorking(_:)#method#static func isWorking(_ slot: PortSlot) -> Bool；src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.slot(at:)#method#private func slot(at portIndex: Int) -> PortSlot?
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 默认值为 C3 即使当前无数据。
**算法及性能：** 最多 2 次线性查找。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-ismergedpassenger-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.isMergedPassenger(_:)#method#public func isMergedPassenger(_ slot: PortSlot) -> Bool`
### DeviceSnapshot.isMergedPassenger(_:)（method）
**完整签名：** `public func isMergedPassenger(_ slot: PortSlot) -> Bool`
**所属类型：** `DeviceSnapshot`
**起止行：** 173–177
**访问级别：** public
**功能与设计目的：** 识别应显示为共用通道乘客的行。
**输入参数：** PortSlot。；CSV 参数：_ slot: PortSlot
**返回值与错误：** pair 合并且 index 为 3/4 且非 owner 时 true。；CSV 返回语义：Bool
**实现流程：** 检查 pairMerged、端口是否在组合、是否非 owner。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.rowDetail(_:)#method#public func rowDetail(_ slot: PortSlot) -> String；src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.rowWattsText(_:)#method#public func rowWattsText(_ slot: PortSlot) -> String；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 非 C3/A 或未合并返回 false。
**算法及性能：** 常数次 getter/比较。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testMergedPairC3OwnsTheReading::func testMergedPairC3OwnsTheReading()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testNotMergedKeepsOriginalBehavior::func testNotMergedKeepsOriginalBehavior()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-rowname-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.rowName(_:)#method#public func rowName(_ slot: PortSlot) -> String`
### DeviceSnapshot.rowName(_:)（method）
**完整签名：** `public func rowName(_ slot: PortSlot) -> String`
**所属类型：** `DeviceSnapshot`
**起止行：** 180–183
**访问级别：** public
**功能与设计目的：** 返回端口行名称，合并 owner 显示 C3+A。
**输入参数：** slot。；CSV 参数：_ slot: PortSlot
**返回值与错误：** 组合 owner 返回 mergedPairName，否则 slot.name。；CSV 返回语义：String
**实现流程：** 判断合并/owner 后选名。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 只改变合并 owner 的显示名。
**算法及性能：** O(1) 加内部查找。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testMergedPairAOwnsWhenC3Idle::func testMergedPairAOwnsWhenC3Idle()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testMergedPairC3OwnsTheReading::func testMergedPairC3OwnsTheReading()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testNotMergedKeepsOriginalBehavior::func testNotMergedKeepsOriginalBehavior()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-rowdetail-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.rowDetail(_:)#method#public func rowDetail(_ slot: PortSlot) -> String`
### DeviceSnapshot.rowDetail(_:)（method）
**完整签名：** `public func rowDetail(_ slot: PortSlot) -> String`
**所属类型：** `DeviceSnapshot`
**起止行：** 186–192
**访问级别：** public
**功能与设计目的：** 生成端口左侧状态文字。
**输入参数：** slot。；CSV 参数：_ slot: PortSlot
**返回值与错误：** 断电/无应答/passenger/空载文字，或格式化 V·A。；CSV 返回语义：String
**实现流程：** 按 enabled、hasData、passenger、idle 顺序判断后格式化。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.isMergedPassenger(_:)#method#public func isMergedPassenger(_ slot: PortSlot) -> Bool
**状态与副作用：** 分配文本。
**并发及生命周期：** 同步纯读。
**边界条件：** 状态优先次序决定显示；V 一位、A 两位。
**算法及性能：** O(1) 加合并查询。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testMergedPairAOwnsWhenC3Idle::func testMergedPairAOwnsWhenC3Idle()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testMergedPairBothWorkingPrefersC3::func testMergedPairBothWorkingPrefersC3()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testMergedPairC3OwnsTheReading::func testMergedPairC3OwnsTheReading()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testMissingPortReadingDoesNotShowOrSumStalePower::func testMissingPortReadingDoesNotShowOrSumStalePower()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testNoDataIsNotMerged::func testNoDataIsNotMerged()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testNotMergedKeepsOriginalBehavior::func testNotMergedKeepsOriginalBehavior()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-rowwattstext-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.rowWattsText(_:)#method#public func rowWattsText(_ slot: PortSlot) -> String`
### DeviceSnapshot.rowWattsText(_:)（method）
**完整签名：** `public func rowWattsText(_ slot: PortSlot) -> String`
**所属类型：** `DeviceSnapshot`
**起止行：** 195–200
**访问级别：** public
**功能与设计目的：** 生成端口右侧功率文字。
**输入参数：** slot。；CSV 参数：_ slot: PortSlot
**返回值与错误：** 断电、无应答/乘客破折号，或 WattStyle.text。；CSV 返回语义：String
**实现流程：** 按 enabled、hasData、passenger 分支，否则格式 watts。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.isMergedPassenger(_:)#method#public func isMergedPassenger(_ slot: PortSlot) -> Bool；src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#WattStyle.text(_:)#method#public static func text(_ w: Double) -> String
**状态与副作用：** 分配字符串。
**并发及生命周期：** 同步纯读。
**边界条件：** 乘客无独立读数；不展示 0 W。
**算法及性能：** O(1) 加合并查询。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testMergedPairC3OwnsTheReading::func testMergedPairC3OwnsTheReading()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testMissingPortReadingDoesNotShowOrSumStalePower::func testMissingPortReadingDoesNotShowOrSumStalePower()`；`src/macos/Tests/CuktechCoreTests/ModelsTests.swift::ModelsTests::testNotMergedKeepsOriginalBehavior::func testNotMergedKeepsOriginalBehavior()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-totalwatts-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalWatts#getter#public var totalWatts: Double { get }`
### DeviceSnapshot.totalWatts（getter）
**完整签名：** `public var totalWatts: Double { get }`
**所属类型：** `DeviceSnapshot`
**起止行：** 203–211
**访问级别：** public
**功能与设计目的：** 聚合四口功率，并对 C3+A 合并值只计一次。
**输入参数：** 读取 ports、pairMerged、owner 与工作状态。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** Double，单位 W；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 未合并时逐槽累加工作 watts；合并时跳过非 owner 的组合端口并累加其余工作端口。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.isWorking(_:)#method#static func isWorking(_ slot: PortSlot) -> Bool；src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalWatts.closure@guard-pairmerged-else-return-ports-reduce-0#closure#closure($0, $1)#callsite#guard pairMerged else { return ports.reduce(0)；src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalWatts.closure@return-ports-reduce-0#closure#closure(sum, slot)#callsite#return ports.reduce(0)
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** idle/未读端口不计；共用 pair 只计 owner。
**算法及性能：** O(n) 端口遍历，n=4。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-totalwatts-closure-guard-pairmerged-else-return-ports-reduce-0-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalWatts.closure@guard-pairmerged-else-return-ports-reduce-0#closure#closure($0, $1)#callsite#guard pairMerged else { return ports.reduce(0)`
### DeviceSnapshot.totalWatts.closure@guard-pairmerged-else-return-ports-reduce-0（closure）
**完整签名：** `closure($0, $1)`
**所属类型：** `DeviceSnapshot.totalWatts`
**起止行：** 204–204
**访问级别：** public
**功能与设计目的：** 对未合并快照累计工作端口功率。
**输入参数：** 累加器与 PortSlot。；CSV 参数：$0, $1
**返回值与错误：** 新 Double 总和。；CSV 返回语义：Void (implicit)
**实现流程：** isWorking 时加 slot.watts，否则保留 sum。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalWatts#getter#public var totalWatts: Double { get }；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 局部累加。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 仅在 pairMerged=false 分支。
**算法及性能：** O(4)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalWatts#getter#public var totalWatts: Double { get }`
**语法位置：** unmerged ports.reduce#1
**触发条件：** pairMerged 为 false。
**捕获值：** 无。
**闭包输入输出：** (Double, PortSlot) -> Double。
**闭包状态变化：** 仅更新局部 sum。

<a id="sym-models-devicesnapshot-totalwatts-closure-return-ports-reduce-0-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalWatts.closure@return-ports-reduce-0#closure#closure(sum, slot)#callsite#return ports.reduce(0)`
### DeviceSnapshot.totalWatts.closure@return-ports-reduce-0（closure）
**完整签名：** `closure(sum, slot)`
**所属类型：** `DeviceSnapshot.totalWatts`
**起止行：** 206–210
**访问级别：** public
**功能与设计目的：** 对合并快照累计工作端口，略过乘客。
**输入参数：** sum 与 slot。；CSV 参数：sum, slot
**返回值与错误：** 更新后的总瓦数。；CSV 返回语义：Void (implicit)
**实现流程：** 先判工作与 pair 非 owner，再决定返回 sum 或加 watts。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalWatts#getter#public var totalWatts: Double { get }；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 局部累加。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 只有 merged branch 执行；C3/A 非 owner 排除。
**算法及性能：** O(4)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalWatts#getter#public var totalWatts: Double { get }`
**语法位置：** `return ports.reduce(0) { sum, slot in ... }`
**触发条件：** `pairMerged` 为 true 时，`reduce` 遍历每个 PortSlot。
**捕获值：** `owner` 局部值与当前 DeviceSnapshot 的 ports/工作状态查询。
**闭包输入输出：** `(sum: Double, slot: PortSlot) -> Double`。
**闭包状态变化：** 不修改外部状态；返回当前累计和或加上该端口 watts 的新和。

<a id="sym-models-devicesnapshot-totaltext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalText#getter#public var totalText: String { get }`
### DeviceSnapshot.totalText（getter）
**完整签名：** `public var totalText: String { get }`
**所属类型：** `DeviceSnapshot`
**起止行：** 213–213
**访问级别：** public
**功能与设计目的：** 生成总功率文本。
**输入参数：** 读取 totalWatts。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 含 W 的 String。；CSV 返回语义：Void (implicit)
**实现流程：** 调用 WattStyle.text(totalWatts)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#WattStyle.text(_:)#method#public static func text(_ w: Double) -> String
**状态与副作用：** 分配字符串。
**并发及生命周期：** 同步纯读。
**边界条件：** 格式继承 WattStyle.format 阈值。
**算法及性能：** O(4) 计算总功率。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-totalcolor-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.totalColor#getter#public var totalColor: RGB { get }`
### DeviceSnapshot.totalColor（getter）
**完整签名：** `public var totalColor: RGB { get }`
**所属类型：** `DeviceSnapshot`
**起止行：** 214–214
**访问级别：** public
**功能与设计目的：** 生成总功率状态色。
**输入参数：** 读取 totalWatts。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** RGB。；CSV 返回语义：Void (implicit)
**实现流程：** 调用 WattStyle.total(totalWatts)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#WattStyle.total(_:)#method#public static func total(_ w: Double) -> RGB
**状态与副作用：** 无外部副作用。
**并发及生命周期：** 同步纯读。
**边界条件：** 阈值继承 WattStyle.total。
**算法及性能：** O(4)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-scenename-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.sceneName#getter#public var sceneName: String { get }`
### DeviceSnapshot.sceneName（getter）
**完整签名：** `public var sceneName: String { get }`
**所属类型：** `DeviceSnapshot`
**起止行：** 215–215
**访问级别：** public
**功能与设计目的：** 模式码转展示名。
**输入参数：** 读取 sceneMode。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 模式名 String。；CSV 返回语义：Void (implicit)
**实现流程：** 调用 SceneMode.name(sceneMode)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#SceneMode.name(_:)#method#public static func name(_ value: Int) -> String
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 未知值按 SceneMode 规则展示。
**算法及性能：** O(4)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-models-devicesnapshot-headline-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#DeviceSnapshot.headline#getter#public var headline: String { get }`
### DeviceSnapshot.headline（getter）
**完整签名：** `public var headline: String { get }`
**所属类型：** `DeviceSnapshot`
**起止行：** 218–224
**访问级别：** public
**功能与设计目的：** 组装设备连接状态摘要。
**输入参数：** 读取 connected、status、firmware、totalText。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 断连返回 status；连接则返回已连接/固件/总输出组合。；CSV 返回语义：Void (implicit)
**实现流程：** 先检查 connected；再按序追加非空固件和总输出并以中点连接。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配数组与字符串。
**并发及生命周期：** 同步纯读。
**边界条件：** firmware nil/空串时省略。
**算法及性能：** O(1)，固定片段。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。



