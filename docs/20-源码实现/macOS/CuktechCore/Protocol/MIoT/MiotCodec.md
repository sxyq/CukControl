# MiotCodec.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`
源码路径：`src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift`  
需求 R-03 BLE 帧、R-05 读数、R-06/R-07/R-08 控制设置。MibleSession 编码/解析，DeviceSession 消费模型；算法同步，无 Actor。测试：`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift`、`MibleSessionTests.swift`。

## 类型与属性

| 类型 | 全部属性/常量 | 语义 |
| --- | --- | --- |
| `MibleChannel` | deviceInfo=0x001c、authCtrl=0x0010、authData=0x0019、cmdSend=0x001a、cmdRecv=0x001b | GATT 通道 raw values |
| `MibleLink` | async throws `write`、`subscribe`、`unsubscribe` | 协议需求，无函数体 |
| `MiotMessage` | raw、opcode、seq、siid、piid、errorCode、valueLength、typeId、valueBytes；isPush、isSetResult、isSetAck、isGetResult、uintValue | 帧字段及分类/读取视图 |
| `MiotCodec` | opSet=0x00、opGet=0x02 | 命令 opcode |
| `PortData` | state、code、current:A、voltage:V；power:W、isIdle | SIID2 单端口解码值 |

## 实现体

<a id="sym-miotcodec-miotmessage-init-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotMessage.init()#initializer#public init()`
### MiotMessage.init()（initializer）
**完整签名：** `public init()`
**所属类型：** `MiotMessage`
**起止行：** 34–34
**访问级别：** public
**功能与设计目的：** 建立空消息模型。
**输入参数：** 无。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 默认字段的 MiotMessage；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 使用属性默认值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只建值。
**并发及生命周期：** 同步值类型、Sendable。
**边界条件：** opcode/标识/长度为 0，raw/valueBytes 空。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-miotmessage-init-raw-opcode-seq-siid-piid-errorcode-valuelength-typeid-valuebytes-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotMessage.init(raw:opcode:seq:siid:piid:errorCode:valueLength:typeId:valueBytes:)#initializer#public init(raw: [UInt8], opcode: UInt8, seq: UInt8, siid: UInt8, piid: UInt16, errorCode: Int = 0, valueLength: Int = 0, typeId: UInt8 = 0, valueBytes: [UInt8] = [])`
### MiotMessage.init(raw:opcode:seq:siid:piid:errorCode:valueLength:typeId:valueBytes:)（initializer）
**完整签名：** `public init(raw: [UInt8], opcode: UInt8, seq: UInt8, siid: UInt8, piid: UInt16, errorCode: Int = 0, valueLength: Int = 0, typeId: UInt8 = 0, valueBytes: [UInt8] = [])`
**所属类型：** `MiotMessage`
**起止行：** 35–46
**访问级别：** public
**功能与设计目的：** 构造解析后的 MIoT 帧对象。
**输入参数：** 原始帧、opcode、seq、siid、piid，以及默认值可覆盖的错误码/长度/type/value。；CSV 参数：raw: [UInt8], opcode: UInt8, seq: UInt8, siid: UInt8, piid: UInt16, errorCode: Int = 0, valueLength: Int = 0, typeId: UInt8 = 0, valueBytes: [UInt8] = []
**返回值与错误：** MiotMessage；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 逐字段赋值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只建值。
**并发及生命周期：** 同步、Sendable 值类型。
**边界条件：** 输入一致性由 parse 校验，本初始化器不验。
**算法及性能：** O(字段数)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-miotmessage-ispush-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotMessage.isPush#getter#public var isPush: Bool { get }`
### MiotMessage.isPush（getter）
**完整签名：** `public var isPush: Bool { get }`
**所属类型：** `MiotMessage`
**起止行：** 48–51
**访问级别：** public
**功能与设计目的：** 区分主动推送与 SET Result。
**输入参数：** opcode/raw length/valueLength/siid/piid/typeId。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 符合 opcode 0x04 且长度规则的 push 为 true。；CSV 返回语义：Void (implicit)
**实现流程：** 先检 opcode 和普通 TLV 长度，再识别 PIID16 空推送特例。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 特殊空推送仅 SIID2、PIID16、raw 11、len/type 为 0。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-miotmessage-issetresult-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotMessage.isSetResult#getter#public var isSetResult: Bool { get }`
### MiotMessage.isSetResult（getter）
**完整签名：** `public var isSetResult: Bool { get }`
**所属类型：** `MiotMessage`
**起止行：** 52–52
**访问级别：** public
**功能与设计目的：** 识别 opcode 0x04 的非 push 结果。
**输入参数：** opcode 与 isPush。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** opcode=0x04 且非 push 时 true。；CSV 返回语义：Void (implicit)
**实现流程：** 按短路布尔表达式求值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 空 PIID16 特例不归为 SET Result。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-miotmessage-issetack-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotMessage.isSetAck#getter#public var isSetAck: Bool { get }`
### MiotMessage.isSetAck（getter）
**完整签名：** `public var isSetAck: Bool { get }`
**所属类型：** `MiotMessage`
**起止行：** 53–53
**访问级别：** public
**功能与设计目的：** 识别 SET ACK opcode。
**输入参数：** opcode。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** opcode==0x01。；CSV 返回语义：Void (implicit)
**实现流程：** 单次比较。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 不再验证其它字段。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-miotmessage-isgetresult-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotMessage.isGetResult#getter#public var isGetResult: Bool { get }`
### MiotMessage.isGetResult（getter）
**完整签名：** `public var isGetResult: Bool { get }`
**所属类型：** `MiotMessage`
**起止行：** 54–54
**访问级别：** public
**功能与设计目的：** 识别 GET Result opcode。
**输入参数：** opcode。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** opcode==0x03。；CSV 返回语义：Void (implicit)
**实现流程：** 单次比较。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 不再验证帧结构。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-miotmessage-uintvalue-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotMessage.uintValue#getter#public var uintValue: UInt32? { get }`
### MiotMessage.uintValue（getter）
**完整签名：** `public var uintValue: UInt32? { get }`
**所属类型：** `MiotMessage`
**起止行：** 57–69
**访问级别：** public
**功能与设计目的：** 把支持长度的 valueBytes 解析为无符号整数。
**输入参数：** valueBytes。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 1/2/4 字节返回 UInt32；其它 nil；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** switch count；2、4 字节按 little-endian 移位组合。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 空/3 字节及其它长度返回 nil。
**算法及性能：** 最多四次移位，O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-miotcodec-buildcommand-seq-siid-piid-value-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotCodec.buildCommand(seq:siid:piid:value:)#method#public static func buildCommand(seq: UInt8, siid: UInt8, piid: UInt16, value: UInt32?) -> [UInt8]`
### MiotCodec.buildCommand(seq:siid:piid:value:)（method）
**完整签名：** `public static func buildCommand(seq: UInt8, siid: UInt8, piid: UInt16, value: UInt32?) -> [UInt8]`
**所属类型：** `MiotCodec`
**起止行：** 80–118
**访问级别：** public
**功能与设计目的：** 生成 MIoT GET/SET 命令帧。
**输入参数：** seq、siid、piid、可选 value。；CSV 参数：seq: UInt8, siid: UInt8, piid: UInt16, value: UInt32?
**返回值与错误：** LE 格式字节数组；不抛错。；CSV 返回语义：[UInt8]
**实现流程：** 有值用 SET，<=255 选 UINT8，否则 UINT32；nil 用 GET+零占位；组帧头、PIID LE、TL 与值。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配新帧数组。
**并发及生命周期：** 同步纯计算。
**边界条件：** 长度固定为 12 或 15；大于 UInt32 已由类型排除。
**算法及性能：** O(帧字节数)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testGetCommandFrame::func testGetCommandFrame()`；`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testSetCommandBigValueUsesUInt32LE::func testSetCommandBigValueUsesUInt32LE()`；`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testSetCommandSmallValueUsesUInt8::func testSetCommandSmallValueUsesUInt8()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-miotcodec-parse-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotCodec.parse(_:)#method#public static func parse(_ pt: [UInt8]) -> MiotMessage?`
### MiotCodec.parse(_:)（method）
**完整签名：** `public static func parse(_ pt: [UInt8]) -> MiotMessage?`
**所属类型：** `MiotCodec`
**起止行：** 120–169
**访问级别：** public
**功能与设计目的：** 校验并解析 MIoT 帧。
**输入参数：** pt：解密后的原始字节。；CSV 参数：_ pt: [UInt8]
**返回值与错误：** 有效帧 MiotMessage；格式不符 nil；不抛错。；CSV 返回语义：MiotMessage?
**实现流程：** 先验头/总长；读取 opcode 与 id；按 SET/GET/ACK/push/Result 解析长度/type/value；SET Result 回落响应解析。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.decodeInline(_:deadline:)#method#private func decodeInline(_ data: [UInt8], deadline: TimeInterval) async throws -> MiotMessage?；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.drainDevicePush()#method#private func drainDevicePush() async throws；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.drainPendingPushes()#method#private func drainPendingPushes() async throws -> Int；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotCodec.hasValidCommandValue(type:length:)#method#private static func hasValidCommandValue(type: UInt8, length: Int) -> Bool；src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotCodec.hasValidResponseValue(type:length:)#method#private static func hasValidResponseValue(type: UInt8, length: Int) -> Bool
**状态与副作用：** 只分配解码字段/值数组。
**并发及生命周期：** 同步；Session 在异步链路调用。
**边界条件：** 最短帧、长度、type、opcode、空 PIID16 推送均有明确分支；未知 opcode nil。
**算法及性能：** O(n) 复制 value bytes，n 为帧长度。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testIdlePortPowerIsZero::func testIdlePortPowerIsZero()`；`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testParseEmptyPortSwitchPush::func testParseEmptyPortSwitchPush()`；`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testParsePortPushFrame::func testParsePortPushFrame()`；`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testParseTooShortReturnsNil::func testParseTooShortReturnsNil()`；`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testPreservesDeviceErrorCodeWithoutReadingItsValue::func testPreservesDeviceErrorCodeWithoutReadingItsValue()`；`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testRejectsTruncatedAndMalformedMiotFrames::func testRejectsTruncatedAndMalformedMiotFrames()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-miotcodec-hasvalidcommandvalue-type-length-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotCodec.hasValidCommandValue(type:length:)#method#private static func hasValidCommandValue(type: UInt8, length: Int) -> Bool`
### MiotCodec.hasValidCommandValue(type:length:)（method）
**完整签名：** `private static func hasValidCommandValue(type: UInt8, length: Int) -> Bool`
**所属类型：** `MiotCodec`
**起止行：** 171–178
**访问级别：** private
**功能与设计目的：** 校验命令 TLV 数据长度。
**输入参数：** type 与 length。；CSV 参数：type: UInt8, length: Int
**返回值与错误：** 只接受 type1/3/5 对应 1/2/4 字节。；CSV 返回语义：Bool
**实现流程：** switch 返回长度相等性。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotCodec.parse(_:)#method#public static func parse(_ pt: [UInt8]) -> MiotMessage?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯计算。
**边界条件：** 其它 type 或长度 false。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-miotcodec-hasvalidresponsevalue-type-length-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotCodec.hasValidResponseValue(type:length:)#method#private static func hasValidResponseValue(type: UInt8, length: Int) -> Bool`
### MiotCodec.hasValidResponseValue(type:length:)（method）
**完整签名：** `private static func hasValidResponseValue(type: UInt8, length: Int) -> Bool`
**所属类型：** `MiotCodec`
**起止行：** 180–188
**访问级别：** private
**功能与设计目的：** 校验响应 TLV type 与数据长度。
**输入参数：** type、length。；CSV 参数：type: UInt8, length: Int
**返回值与错误：** 按 0x00/0xF0、0x10、0x30、0x50 接受指定组合。；CSV 返回语义：Bool
**实现流程：** switch 匹配长度规则。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotCodec.parse(_:)#method#public static func parse(_ pt: [UInt8]) -> MiotMessage?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯计算。
**边界条件：** 错误码 0xF0 可零长度；未知 type false。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-portdata-init-state-code-current-voltage-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.init(state:code:current:voltage:)#initializer#public init(state: UInt8, code: UInt8, current: Double, voltage: Double)`
### PortData.init(state:code:current:voltage:)（initializer）
**完整签名：** `public init(state: UInt8, code: UInt8, current: Double, voltage: Double)`
**所属类型：** `PortData`
**起止行：** 200–205
**访问级别：** public
**功能与设计目的：** 构造缩放后的端口读数。
**输入参数：** 状态、code、电流 A、电压 V。；CSV 参数：state: UInt8, code: UInt8, current: Double, voltage: Double
**返回值与错误：** PortData；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 逐字段赋值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只建值。
**并发及生命周期：** 同步 Sendable 值类型。
**边界条件：** 不校验数值范围。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-portdata-power-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.power#getter#public var power: Double { get }`
### PortData.power（getter）
**完整签名：** `public var power: Double { get }`
**所属类型：** `PortData`
**起止行：** 208–208
**访问级别：** public
**功能与设计目的：** 计算并按 0.1 W 量化功率。
**输入参数：** current A 与 voltage V。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 四舍五入到 0.1 W。；CSV 返回语义：Void (implicit)
**实现流程：** 乘 V*A*10，ties-to-even 舍入后除 10。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 不处理负值或溢出。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-portdata-isidle-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.isIdle#getter#public var isIdle: Bool { get }`
### PortData.isIdle（getter）
**完整签名：** `public var isIdle: Bool { get }`
**所属类型：** `PortData`
**起止行：** 209–209
**访问级别：** public
**功能与设计目的：** 判断端口 state=0 的空载状态。
**输入参数：** state。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** state==0x00。；CSV 返回语义：Void (implicit)
**实现流程：** 单次比较。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 其它状态都视为非空载。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-portdata-parse-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.parse(_:)#method#public static func parse(_ valueBytes: [UInt8]?) -> PortData?`
### PortData.parse(_:)（method）
**完整签名：** `public static func parse(_ valueBytes: [UInt8]?) -> PortData?`
**所属类型：** `PortData`
**起止行：** 211–214
**访问级别：** public
**功能与设计目的：** 从四字节端口 payload 解出状态、电流和电压。
**输入参数：** 可选 valueBytes。；CSV 参数：_ valueBytes: [UInt8]?
**返回值与错误：** 严格 4 字节时返回 PortData，否则 nil。；CSV 返回语义：PortData?
**实现流程：** 校验数组存在且 count=4；byte2/byte3 各除以 10 转 A/V，再初始化。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.handlePush(_:from:)#method#private func handlePush(_ message: MiotMessage, from session: MibleSession)；src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce()#method#private func refreshOnce() async throws；src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.refreshOnce().closure@if-let-m-try-await-withtransactionlock-urgent-false#closure#closure()#callsite#if let m = try await withTransactionLock(urgent: false,#occurrence#3；src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配值类型。
**并发及生命周期：** 同步纯计算。
**边界条件：** 缺失或长度不等 4 返回 nil。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testIdlePortPowerIsZero::func testIdlePortPowerIsZero()`；`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testParseEmptyPortSwitchPush::func testParseEmptyPortSwitchPush()`；`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testParsePortPushFrame::func testParsePortPushFrame()`；`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testParseTooShortReturnsNil::func testParseTooShortReturnsNil()`；`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testPreservesDeviceErrorCodeWithoutReadingItsValue::func testPreservesDeviceErrorCodeWithoutReadingItsValue()`；`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testRejectsTruncatedAndMalformedMiotFrames::func testRejectsTruncatedAndMalformedMiotFrames()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miotcodec-portdata-portname-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -> String`
### PortData.portName(_:)（method）
**完整签名：** `public static func portName(_ index: Int) -> String`
**所属类型：** `PortData`
**起止行：** 217–219
**访问级别：** public
**功能与设计目的：** 按 1-based index 生成端口名。
**输入参数：** index。；CSV 参数：_ index: Int
**返回值与错误：** 4 为 A，其余为 C+index；不抛错。；CSV 返回语义：String
**实现流程：** 单条件格式化。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.runCapture(session:port:onUpdate:)#method#private func runCapture(session: MibleSession, port: Int, onUpdate: @Sendable (CaptureAccumulator) -> Void, onFinish: @Sendable ([CaptureResult]) async -> Void) async；src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setCountdown(port:minutes:)#method#public func setCountdown(port: Int, minutes: Int) async throws；src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setProtocol(_:port:on:)#method#public func setProtocol(_ cap: ProtocolCap, port: Int, on: Bool) async throws；src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.setProtocol(_:port:on:).closure@try-await-withtransactionlock-urgent-true#closure#closure()#callsite#try await withTransactionLock(urgent: true)；src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.startCapture(port:onUpdate:)#method#public func startCapture(port: Int, onUpdate: @escaping @Sendable (CaptureAccumulator) -> Void, onFinish: @escaping @Sendable ([CaptureResult]) async -> Void) -> Bool；src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.init(portIndex:startedAt:endedAt:stats:reason:firmware:)#initializer#public init(portIndex: Int, startedAt: Date, endedAt: Date, stats: CaptureAccumulator, reason: CaptureEndReason, firmware: String?)；src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#PortSlot.name#getter#public var name: String { get }；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#getter#var body: some View { get }；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview#closure#closure()#callsite#ScrollView；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18#closure#closure()#callsite#VStack(alignment: .leading, spacing: 18)；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack#closure#closure()#callsite#HStack；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-14#closure#closure()#callsite#HStack(spacing: 14)；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-14.closure@foreach-ports#closure#closure(port)#callsite#ForEach(ports)；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-14.closure@foreach-ports.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@menu#closure#closure()#callsite#Menu("采样明细") {；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@menu.closure@foreach-records-sorted-0-portindex-1-portindex#closure#closure(record)#callsite#ForEach(records.sorted { $0.portIndex < $1.portIndex }) < $1.portIndex })；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8#closure#closure()#callsite#VStack(alignment: .leading, spacing: 8)；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8.closure@foreach-ports#closure#closure(port)#callsite#ForEach(ports)；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8.closure@foreach-ports.closure@hstack-alignment-firsttextbaseline#closure#closure()#callsite#HStack(alignment: .firstTextBaseline)；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8.closure@foreach-ports.closure@hstack-alignment-firsttextbaseline.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.exportCSV()#method#private func exportCSV()；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#getter#var body: some View { get }；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18#closure#closure()#callsite#VStack(alignment: .leading, spacing: 18)；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack#closure#closure()#callsite#HStack；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@vstack-alignment-leading-spacing-4.closure@hstack-spacing-7#closure#closure()#callsite#HStack(spacing: 7)；src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#ChargerMetalView.buildDevice()#method#private func buildDevice() throws；src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.makeNSView(context:)#method#func makeNSView(context: Context) -> NSPopUpButton；src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:)#initializer#init(model: PanelModel, compact: Bool = false, focusedPort: Int? = nil, onSelectPort: @escaping (Int?) -> Void = { _ in })；src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@portnames-1-4-map#closure#closure($0)#callsite#portNames = (1...4).map；src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setPort(_:_:)#method#func setPort(_ index: Int, _ enabled: Bool)；src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body#getter#var body: some View { get }；src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)；src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack#closure#closure()#callsite#HStack；src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack.closure@picker-selection-port#closure#closure()#callsite#Picker("关闭", selection: $port) {；src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockScheduleView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack.closure@picker-selection-port.closure@foreach-1-4-id-self#closure#closure($0)#callsite#ForEach(1...4, id: \.self)；src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsAction.name#getter#var name: String { get }；src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:)#method#private func countdownButton(port: Int, current: Int?) -> some View；src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection#getter#private var powerSection: some View { get }；src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section#closure#closure()#callsite#section("供电") {；src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self#closure#closure(port)#callsite#ForEach(1...4, id: \.self)；src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)；src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection#getter#private var timerSection: some View { get }；src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol#closure#closure()#callsite#section("充电器分钟倒计时", subtitle: "蓝牙写入后由充电器执行；断网、蓝牙断开或退出 CukControl 后仍有效。") {；src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self#closure#closure(port)#callsite#ForEach(1...4, id: \.self)；src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配字符串。
**并发及生命周期：** 同步。
**边界条件：** 输入不夹限。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiotCodecTests.swift::MiotCodecTests::testPortNames::func testPortNames()`；本轮未运行 XCTest，执行状态未验证。



