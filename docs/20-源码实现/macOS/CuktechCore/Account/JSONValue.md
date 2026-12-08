# JSONValue.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`  
源码路径：`src/macos/Sources/CuktechCore/Account/JSONValue.swift`

## 类型与属性

`JSONValue` 是 indirect、Sendable、Equatable 枚举，包含 null、bool、number（保留原文）、string、array、object。嵌套 `ParseError` 含 unexpectedEnd、unexpectedCharacter(Character, at: Int)、badEscape；`Parser` 持有 UTF-8 bytes 与可变游标 i。逐项说明下列全部 29 个当前索引实现体。

## 实现体

<a id="sym-jsonvalue-jsonvalue-flatstring-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.flatString()#method#public func flatString() -> String`
### JSONValue.flatString()（method）
**所属类型：** `JSONValue`
**完整签名：** `public func flatString() -> String`
**起止行：** 20–28
**访问级别：** public
**功能与设计目的：** 把值转换成云字段文本。
**输入参数：** 无显式参数；读取当前 JSONValue 或 ParseError 的关联值。
**返回值与错误：** 按 case 输出字符串、原数字、布尔或空串；数组/对象递归 rawText。
**实现流程：** 按 case 输出字符串、原数字、布尔或空串；数组/对象递归 rawText。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.rawText()#method#public func rawText() -> String
**状态与副作用：** 复合值生成 JSON；空串不区分 null 与空串。
**并发及生命周期：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
**边界条件：** 复合值生成 JSON；空串不区分 null 与空串。
**算法及性能：** O(1) 标量；复合值随输出长度增长。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueParseAndSerialize::func testJSONValueParseAndSerialize() throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-stringvalue-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.stringValue#getter#public var stringValue: String? { get }`
### JSONValue.stringValue（getter）
**所属类型：** `JSONValue`
**完整签名：** `public var stringValue: String? { get }`
**起止行：** 30–33
**访问级别：** public
**功能与设计目的：** 提取 string 关联值。
**输入参数：** 无显式参数；读取当前 JSONValue 或 ParseError 的关联值。
**返回值与错误：** 仅 .string 返回值，否则 nil。
**实现流程：** 仅 .string 返回值，否则 nil。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
**边界条件：** 纯读。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueParseAndSerialize::func testJSONValueParseAndSerialize() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueEscapes::func testJSONValueEscapes() throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-objectvalue-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.objectValue#getter#public var objectValue: [String: JSONValue]? { get }`
### JSONValue.objectValue（getter）
**所属类型：** `JSONValue`
**完整签名：** `public var objectValue: [String: JSONValue]? { get }`
**起止行：** 35–38
**访问级别：** public
**功能与设计目的：** 提取 object 字典。
**输入参数：** 无显式参数；读取当前 JSONValue 或 ParseError 的关联值。
**返回值与错误：** 仅 .object 返回字典，否则 nil。
**实现流程：** 仅 .object 返回字典，否则 nil。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
**边界条件：** 纯读。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testParseFlatJsonStripsMarkers::func testParseFlatJsonStripsMarkers()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testParseFlatJsonToleratesGarbage::func testParseFlatJsonToleratesGarbage()`（经 XiaomiClient.parseFlatJson 调用）；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-arrayvalue-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.arrayValue#getter#public var arrayValue: [JSONValue]? { get }`
### JSONValue.arrayValue（getter）
**所属类型：** `JSONValue`
**完整签名：** `public var arrayValue: [JSONValue]? { get }`
**起止行：** 40–43
**访问级别：** public
**功能与设计目的：** 提取 array 关联值。
**输入参数：** 无显式参数；读取当前 JSONValue 或 ParseError 的关联值。
**返回值与错误：** 仅 .array 返回数组，否则 nil。
**实现流程：** 仅 .array 返回数组，否则 nil。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
**边界条件：** 纯读。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testLoginThenListDevices::func testLoginThenListDevices() async throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testBeaconKeyPathForBleCandidateWithoutListedToken::func testBeaconKeyPathForBleCandidateWithoutListedToken() async throws`（经 XiaomiClient.devices 调用）；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-intvalue-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.intValue#getter#public var intValue: Int? { get }`
### JSONValue.intValue（getter）
**所属类型：** `JSONValue`
**完整签名：** `public var intValue: Int? { get }`
**起止行：** 45–60
**访问级别：** public
**功能与设计目的：** 将 number/string/bool 转 Int。
**输入参数：** 无显式参数；读取当前 JSONValue 或 ParseError 的关联值。
**返回值与错误：** number 先 Int；否则以 POSIX Decimal 检整数及 Int64 边界；string 去空白解析；bool 映射 1/0。
**实现流程：** number 先 Int；否则以 POSIX Decimal 检整数及 Int64 边界；string 去空白解析；bool 映射 1/0。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 失败、非整数、溢出返回 nil；小数只接受精确整数。
**并发及生命周期：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
**边界条件：** 失败、非整数、溢出返回 nil；小数只接受精确整数。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueParseAndSerialize::func testJSONValueParseAndSerialize() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONIntegerConversionRejectsOutOfRangeNumbers::func testJSONIntegerConversionRejectsOutOfRangeNumbers() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testHasValueAndIsCodeZero::func testHasValueAndIsCodeZero() throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-doublevalue-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.doubleValue#getter#public var doubleValue: Double? { get }`
### JSONValue.doubleValue（getter）
**所属类型：** `JSONValue`
**完整签名：** `public var doubleValue: Double? { get }`
**起止行：** 62–69
**访问级别：** public
**功能与设计目的：** 把 number/string/bool 转 Double。
**输入参数：** 无显式参数；读取当前 JSONValue 或 ParseError 的关联值。
**返回值与错误：** number 直接解析；string 去空白解析；bool 转 1/0。
**实现流程：** number 直接解析；string 去空白解析；bool 转 1/0。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 解析失败或其他 case 返回 nil；浮点精度受 Double 限制。
**并发及生命周期：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
**边界条件：** 解析失败或其他 case 返回 nil；浮点精度受 Double 限制。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有已确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-boolvalue-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.boolValue#getter#public var boolValue: Bool { get }`
### JSONValue.boolValue（getter）
**所属类型：** `JSONValue`
**完整签名：** `public var boolValue: Bool { get }`
**起止行：** 72–79
**访问级别：** public
**功能与设计目的：** 按客户端规则将值转换为 Bool。
**输入参数：** 无显式参数；读取当前 JSONValue 或 ParseError 的关联值。
**返回值与错误：** bool 原值；number 转 Double 判非零；string 仅匹配 true/True/1；其他 false。
**实现流程：** bool 原值；number 转 Double 判非零；string 仅匹配 true/True/1；其他 false。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.boolValue.closure@case-number-let-n-return-double-n-map#closure#closure($0)#callsite#case .number(let n): return Double(n).map
**状态与副作用：** 解析失败为 false；字符串大小写敏感。
**并发及生命周期：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
**边界条件：** 解析失败为 false；字符串大小写敏感。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueParseAndSerialize::func testJSONValueParseAndSerialize() throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-boolvalue-closure-case-number-let-n-return-double-n-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.boolValue.closure@case-number-let-n-return-double-n-map#closure#closure($0)#callsite#case .number(let n): return Double(n).map`
### JSONValue.boolValue.closure@case-number-let-n-return-double-n-map（closure）
**所属类型：** `JSONValue.boolValue`
**完整签名：** `closure($0)`
**起止行：** 75–75
**访问级别：** public
**功能与设计目的：** 将可解析 Double 转非零判断。
**输入参数：** $0
**返回值与错误：** Optional.map 收到 Double 并比较 != 0。
**实现流程：** Optional.map 收到 Double 并比较 != 0。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.boolValue#getter#public var boolValue: Bool { get }；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 解析失败不触发，状态不变。
**并发及生命周期：** 在父函数同步执行；仅读取当前元素或父值，不创建任务。
**边界条件：** 解析失败不触发，状态不变。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有已确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.boolValue#getter#public var boolValue: Bool { get }`
**语法位置：** `case-number-let-n-return-double-n-map`
**触发条件：** 外层 Optional.map 解析 number 时。
**捕获值：** 已解析的 Double；无外部可变捕获。
**闭包输入输出：** `$0` → Bool。
**闭包状态变化：** 无。

<a id="sym-jsonvalue-jsonvalue-subscript-key-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.subscript(key:)#getter#public subscript(key: String) -> JSONValue? { get }`
### JSONValue.subscript(key:)（getter）
**所属类型：** `JSONValue`
**完整签名：** `public subscript(key: String) -> JSONValue? { get }`
**起止行：** 82–85
**访问级别：** public
**功能与设计目的：** 通过字符串键读取 JSON 对象字段。
**输入参数：** `key: String`，字典查找键；空键按普通键处理。
**返回值与错误：** `JSONValue?`；仅 `self` 为 `.object` 且含该键时返回值，否则为 `nil`；不抛错。
**实现流程：** 对 `.object` 取出字典并按 `key` 查找；其他枚举分支直接返回 `nil`。
**调用关系：** 由 JSON 字段解析调用；本文件内无直接被调方法。
**状态与副作用：** 只读字典，不修改 JSONValue。
**并发及生命周期：** 同步读取 Sendable 值；无共享可变状态。
**边界条件：** 非对象与缺失键均返回 `nil`。
**算法及性能：** 字典平均 O(1) 查找；不创建额外集合。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueParseAndSerialize::func testJSONValueParseAndSerialize() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueEscapes::func testJSONValueEscapes() throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-subscript-index-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.subscript(index:)#getter#public subscript(index: Int) -> JSONValue? { get }`
### JSONValue.subscript(index:)（getter）
**所属类型：** `JSONValue`
**完整签名：** `public subscript(index: Int) -> JSONValue? { get }`
**起止行：** 88–91
**访问级别：** public
**功能与设计目的：** 通过整数下标读取 JSON 数组元素。
**输入参数：** `index: Int`，从 0 起的数组位置；负数不做特殊转换。
**返回值与错误：** `JSONValue?`；仅 `self` 为 `.array` 且 `index` 属于数组索引范围时返回元素，否则为 `nil`；不抛错。
**实现流程：** 检查枚举分支及 `a.indices.contains(index)`；通过后读取 `a[index]`。
**调用关系：** 由 JSON 数组字段读取调用；本文件内无直接被调方法。
**状态与副作用：** 只读数组，不修改 JSONValue。
**并发及生命周期：** 同步读取 Sendable 值；无共享可变状态。
**边界条件：** 非数组、负数及越界下标均返回 `nil`。
**算法及性能：** 数组索引读取 O(1)；不创建额外集合。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueParseAndSerialize::func testJSONValueParseAndSerialize() throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-isobject-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.isObject#getter#public var isObject: Bool { get }`
### JSONValue.isObject（getter）
**所属类型：** `JSONValue`
**完整签名：** `public var isObject: Bool { get }`
**起止行：** 93–93
**访问级别：** public
**功能与设计目的：** 判断当前值是否为 `.object` 分支。
**输入参数：** 无显式参数；读取当前 JSONValue 的枚举分支。
**返回值与错误：** `Bool`；为 `.object` 时返回 true，否则返回 false；不抛错。
**实现流程：** 读取 `objectValue`，非 nil 时返回 true。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无额外副作用。
**并发及生命周期：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
**边界条件：** 枚举分支不匹配时返回 false。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有已确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-isarray-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.isArray#getter#public var isArray: Bool { get }`
### JSONValue.isArray（getter）
**所属类型：** `JSONValue`
**完整签名：** `public var isArray: Bool { get }`
**起止行：** 94–94
**访问级别：** public
**功能与设计目的：** 判断当前值是否为 `.array` 分支。
**输入参数：** 无显式参数；读取当前 JSONValue 的枚举分支。
**返回值与错误：** `Bool`；为 `.array` 时返回 true，否则返回 false；不抛错。
**实现流程：** 读取 `arrayValue`，非 nil 时返回 true。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无额外副作用。
**并发及生命周期：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
**边界条件：** 枚举分支不匹配时返回 false。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有已确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-rawtext-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.rawText()#method#public func rawText() -> String`
### JSONValue.rawText()（method）
**所属类型：** `JSONValue`
**完整签名：** `public func rawText() -> String`
**起止行：** 99–111
**访问级别：** public
**功能与设计目的：** 序列化为紧凑 JSON。
**输入参数：** 无显式参数；读取当前 JSONValue 或 ParseError 的关联值。
**返回值与错误：** 按 case 输出；数组递归保序；对象键排序、转义键并递归编码值。
**实现流程：** 按 case 输出；数组递归保序；对象键排序、转义键并递归编码值。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.flatString()#method#public func flatString() -> String；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.escape(_:)#method#static func escape(_ s: String) -> String；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.rawText().closure@let-body-o-keys-sorted-map#closure#closure($0)#callsite#let body = o.keys.sorted().map；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.rawText().closure@return-a-map#closure#closure($0)#callsite#return "[" + a.map
**状态与副作用：** 返回新文本；number 原文直出，因此输入必须合法。
**并发及生命周期：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
**边界条件：** 返回新文本；number 原文直出，因此输入必须合法。
**算法及性能：** O(n+k log k)，k 为对象键数；递归深度随嵌套增加。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueEscapes::func testJSONValueEscapes() throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-rawtext-closure-return-a-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.rawText().closure@return-a-map#closure#closure($0)#callsite#return "[" + a.map`
### JSONValue.rawText().closure@return-a-map（closure）
**所属类型：** `JSONValue.rawText()`
**完整签名：** `closure($0)`
**起止行：** 106–106
**访问级别：** public
**功能与设计目的：** 序列化数组的单个值。
**输入参数：** $0
**返回值与错误：** map 对当前 JSONValue 调 rawText。
**实现流程：** map 对当前 JSONValue 调 rawText。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.rawText()#method#public func rawText() -> String；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 返回元素文本，无状态变化。
**并发及生命周期：** 在父函数同步执行；仅读取当前元素或父值，不创建任务。
**边界条件：** 返回元素文本，无状态变化。
**算法及性能：** 总工作量与子树大小成正比。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有已确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.rawText()#method#public func rawText() -> String`
**语法位置：** `return-a-map`
**触发条件：** 外层 Optional.map 解析 number 时。
**捕获值：** 已解析的 Double；无外部可变捕获。
**闭包输入输出：** `$0` → Bool。
**闭包状态变化：** 无。

<a id="sym-jsonvalue-jsonvalue-rawtext-closure-let-body-o-keys-sorted-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.rawText().closure@let-body-o-keys-sorted-map#closure#closure($0)#callsite#let body = o.keys.sorted().map`
### JSONValue.rawText().closure@let-body-o-keys-sorted-map（closure）
**所属类型：** `JSONValue.rawText()`
**完整签名：** `closure($0)`
**起止行：** 108–108
**访问级别：** public
**功能与设计目的：** 序列化已排序对象键的一项。
**输入参数：** $0
**返回值与错误：** 转义 key、递归序列化对应 value，拼成 key:value。
**实现流程：** 转义 key、递归序列化对应 value，拼成 key:value。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.rawText()#method#public func rawText() -> String；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.escape(_:)#method#static func escape(_ s: String) -> String
**状态与副作用：** 返回成员文本；key 来自该字典。
**并发及生命周期：** 在父函数同步执行；仅读取当前元素或父值，不创建任务。
**边界条件：** 返回成员文本；key 来自该字典。
**算法及性能：** 每键编码线性；外层排序 O(k log k)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueEscapes::func testJSONValueEscapes() throws`（经所属父实现体调用）；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.rawText()#method#public func rawText() -> String`
**语法位置：** `let-body-o-keys-sorted-map`
**触发条件：** 外层 Optional.map 解析 number 时。
**捕获值：** 已解析的 Double；无外部可变捕获。
**闭包输入输出：** `$0` → Bool。
**闭包状态变化：** 无。

<a id="sym-jsonvalue-jsonvalue-token-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.token(_:)#method#public static func token(_ raw: String?) -> String`
### JSONValue.token(_:)（method）
**所属类型：** `JSONValue`
**完整签名：** `public static func token(_ raw: String?) -> String`
**起止行：** 114–118
**访问级别：** public
**功能与设计目的：** 编码 JSON token。
**输入参数：** _ raw: String?
**返回值与错误：** nil -> null；Int 可解析文本原样作为数字；其他文本 escape 加引号。
**实现流程：** nil -> null；Int 可解析文本原样作为数字；其他文本 escape 加引号。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.collectDevices(region:homes:)#method#private func collectDevices(region: String, homes: JSONValue) async throws -> [RawDevice]；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.fetchBeaconKeyToken(region:did:)#method#public func fetchBeaconKeyToken(region: String, did: String) async throws -> String?；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.escape(_:)#method#static func escape(_ s: String) -> String
**状态与副作用：** 总返回 String。
**并发及生命周期：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
**边界条件：** 总返回 String。
**算法及性能：** 小数/指数形式按字符串处理；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有已确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-escape-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.escape(_:)#method#static func escape(_ s: String) -> String`
### JSONValue.escape(_:)（method）
**所属类型：** `JSONValue`
**完整签名：** `static func escape(_ s: String) -> String`
**起止行：** 120–139
**访问级别：** internal（未显式声明）
**功能与设计目的：** 转义 JSON 字符串。
**输入参数：** _ s: String
**返回值与错误：** 遍历 Unicode scalar，转义引号、反斜线及 U+0000…001F，其余追加原 scalar。
**实现流程：** 遍历 Unicode scalar，转义引号、反斜线及 U+0000…001F，其余追加原 scalar。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.rawText()#method#public func rawText() -> String；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.rawText().closure@let-body-o-keys-sorted-map#closure#closure($0)#callsite#let body = o.keys.sorted().map；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.token(_:)#method#public static func token(_ raw: String?) -> String；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 返回新字符串。
**并发及生命周期：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
**边界条件：** 返回新字符串。
**算法及性能：** O(n) 时间和输出空间。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有已确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-parseerror-description-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.ParseError.description#getter#public var description: String { get }`
### JSONValue.ParseError.description（getter）
**所属类型：** `JSONValue.ParseError`
**完整签名：** `public var description: String { get }`
**起止行：** 148–154
**访问级别：** public
**功能与设计目的：** 把 ParseError 转为中文文本。
**输入参数：** 无显式参数；读取当前 JSONValue 或 ParseError 的关联值。
**返回值与错误：** 按错误 case 生成描述，字符索引为解析 byte offset。
**实现流程：** 按错误 case 生成描述，字符索引为解析 byte offset。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 返回 String。
**并发及生命周期：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
**边界条件：** 返回 String。
**算法及性能：** 描述长度随错误字符文本增长。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有已确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-parse-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.parse(_:)#method#public static func parse(_ text: String) throws -> JSONValue`
### JSONValue.parse(_:)（method）
**所属类型：** `JSONValue`
**完整签名：** `public static func parse(_ text: String) throws -> JSONValue`
**起止行：** 157–165
**访问级别：** public
**功能与设计目的：** 解析完整 JSON 根值并拒绝尾随内容。
**输入参数：** _ text: String
**返回值与错误：** 转为 UTF-8；解析一个值；跳 JSON 空白；若仍有字节抛 unexpectedCharacter。
**实现流程：** 转为 UTF-8；解析一个值；跳 JSON 空白；若仍有字节抛 unexpectedCharacter。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.parseOrNil(_:)#method#public static func parseOrNil(_ text: String) -> JSONValue?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** throws ParseError：unexpectedEnd/unexpectedCharacter/badEscape。
**并发及生命周期：** 同步调用；解析器仅为本次输入创建，函数结束后释放；无后台任务或共享可变状态。
**边界条件：** throws ParseError：unexpectedEnd/unexpectedCharacter/badEscape。
**算法及性能：** 只跳空格/TAB/LF/CR；O(n) 时间及输入/树空间。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有已确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-parseornil-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.parseOrNil(_:)#method#public static func parseOrNil(_ text: String) -> JSONValue?`
### JSONValue.parseOrNil(_:)（method）
**所属类型：** `JSONValue`
**完整签名：** `public static func parseOrNil(_ text: String) -> JSONValue?`
**起止行：** 168–170
**访问级别：** public
**功能与设计目的：** 提供非抛错解析入口。
**输入参数：** _ text: String
**返回值与错误：** 调用 parse，以 try? 把错误转 nil。
**实现流程：** 调用 parse，以 try? 把错误转 nil。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFlatJson(_:)#method#static func parseFlatJson(_ text: String) -> [String: String]；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.parse(_:)#method#public static func parse(_ text: String) throws -> JSONValue
**状态与副作用：** 成功 JSONValue，失败 nil，不保留错误类别。
**并发及生命周期：** 同步调用；解析器仅为本次输入创建，函数结束后释放；无后台任务或共享可变状态。
**边界条件：** 成功 JSONValue，失败 nil，不保留错误类别。
**算法及性能：** 与 parse 同阶。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有已确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-parser-init-bytes-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.init(bytes:)#initializer#init(bytes: [UInt8])`
### JSONValue.Parser.init(bytes:)（initializer）
**所属类型：** `JSONValue.Parser`
**完整签名：** `init(bytes: [UInt8])`
**起止行：** 176–176
**访问级别：** internal（未显式声明）
**功能与设计目的：** 初始化字节输入和游标。
**输入参数：** bytes: [UInt8]
**返回值与错误：** 保存 bytes；i 保持默认 0。
**实现流程：** 保存 bytes；i 保持默认 0。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 不抛错、不验证输入。
**并发及生命周期：** 同步 mutating 当前 Parser 值；bytes 与游标 i 随本次解析实例生命周期结束，不共享到其他调用。
**边界条件：** 不抛错、不验证输入。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueParseAndSerialize::func testJSONValueParseAndSerialize() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueRejectsInvalidNumbersAndTrailingContent::func testJSONValueRejectsInvalidNumbersAndTrailingContent()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueReportsUnexpectedLiteralByteAndEnd::func testJSONValueReportsUnexpectedLiteralByteAndEnd()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONIntegerConversionRejectsOutOfRangeNumbers::func testJSONIntegerConversionRejectsOutOfRangeNumbers() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueRejectsUnescapedControlCharacters::func testJSONValueRejectsUnescapedControlCharacters()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueEscapes::func testJSONValueEscapes() throws`（由 JSONValue.parse 进入）；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-parser-skipwhitespace-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.skipWhitespace()#method#mutating func skipWhitespace()`
### JSONValue.Parser.skipWhitespace()（method）
**所属类型：** `JSONValue.Parser`
**完整签名：** `mutating func skipWhitespace()`
**起止行：** 178–183
**访问级别：** internal（未显式声明）
**功能与设计目的：** 跳过 JSON 空白。
**输入参数：** 无显式参数；读取当前解析器的 UTF-8 bytes 与游标 i。
**返回值与错误：** 仅当 byte 是空格/TAB/LF/CR 时递增 i。
**实现流程：** 仅当 byte 是空格/TAB/LF/CR 时递增 i。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseArray()#method#mutating func parseArray() throws -> JSONValue；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseObject()#method#mutating func parseObject() throws -> JSONValue；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseValue()#method#mutating func parseValue() throws -> JSONValue；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 原地改变局部 Parser 游标。
**并发及生命周期：** 同步 mutating 当前 Parser 值；bytes 与游标 i 随本次解析实例生命周期结束，不共享到其他调用。
**边界条件：** 原地改变局部 Parser 游标。
**算法及性能：** 不接受其他 Unicode 空白；O(k)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueParseAndSerialize::func testJSONValueParseAndSerialize() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueRejectsInvalidNumbersAndTrailingContent::func testJSONValueRejectsInvalidNumbersAndTrailingContent()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueReportsUnexpectedLiteralByteAndEnd::func testJSONValueReportsUnexpectedLiteralByteAndEnd()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONIntegerConversionRejectsOutOfRangeNumbers::func testJSONIntegerConversionRejectsOutOfRangeNumbers() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueRejectsUnescapedControlCharacters::func testJSONValueRejectsUnescapedControlCharacters()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueEscapes::func testJSONValueEscapes() throws`（由 JSONValue.parse 进入）；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-parser-parsevalue-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseValue()#method#mutating func parseValue() throws -> JSONValue`
### JSONValue.Parser.parseValue()（method）
**所属类型：** `JSONValue.Parser`
**完整签名：** `mutating func parseValue() throws -> JSONValue`
**起止行：** 185–198
**访问级别：** internal（未显式声明）
**功能与设计目的：** 识别当前 JSON 值。
**输入参数：** 无显式参数；读取当前解析器的 UTF-8 bytes 与游标 i。
**返回值与错误：** 先跳空白，再按首 byte 分派 object/array/string/true/false/null，其他进入数字解析。
**实现流程：** 先跳空白，再按首 byte 分派 object/array/string/true/false/null，其他进入数字解析。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseArray()#method#mutating func parseArray() throws -> JSONValue；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseObject()#method#mutating func parseObject() throws -> JSONValue；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.expect(_:)#method#mutating func expect(_ literal: String) throws；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseArray()#method#mutating func parseArray() throws -> JSONValue；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseNumber()#method#mutating func parseNumber() throws -> String；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseObject()#method#mutating func parseObject() throws -> JSONValue；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseString()#method#mutating func parseString() throws -> String；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.skipWhitespace()#method#mutating func skipWhitespace()
**状态与副作用：** 返回 JSONValue；子解析错误传播，输入耗尽 unexpectedEnd。
**并发及生命周期：** 同步 mutating 当前 Parser 值；bytes 与游标 i 随本次解析实例生命周期结束，不共享到其他调用。
**边界条件：** 返回 JSONValue；子解析错误传播，输入耗尽 unexpectedEnd。
**算法及性能：** 整体 O(n)，递归深度随 JSON 嵌套。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueParseAndSerialize::func testJSONValueParseAndSerialize() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueRejectsInvalidNumbersAndTrailingContent::func testJSONValueRejectsInvalidNumbersAndTrailingContent()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueReportsUnexpectedLiteralByteAndEnd::func testJSONValueReportsUnexpectedLiteralByteAndEnd()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONIntegerConversionRejectsOutOfRangeNumbers::func testJSONIntegerConversionRejectsOutOfRangeNumbers() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueRejectsUnescapedControlCharacters::func testJSONValueRejectsUnescapedControlCharacters()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueEscapes::func testJSONValueEscapes() throws`（由 JSONValue.parse 进入）；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-parser-expect-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.expect(_:)#method#mutating func expect(_ literal: String) throws`
### JSONValue.Parser.expect(_:)（method）
**所属类型：** `JSONValue.Parser`
**完整签名：** `mutating func expect(_ literal: String) throws`
**起止行：** 200–208
**访问级别：** internal（未显式声明）
**功能与设计目的：** 验证字面量 UTF-8 字节。
**输入参数：** _ literal: String
**返回值与错误：** 逐 byte 比较并推进 i；耗尽 unexpectedEnd，不匹配 unexpectedCharacter。
**实现流程：** 逐 byte 比较并推进 i；耗尽 unexpectedEnd，不匹配 unexpectedCharacter。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseValue()#method#mutating func parseValue() throws -> JSONValue；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无返回值；可抛 ParseError。
**并发及生命周期：** 同步 mutating 当前 Parser 值；bytes 与游标 i 随本次解析实例生命周期结束，不共享到其他调用。
**边界条件：** 无返回值；可抛 ParseError。
**算法及性能：** 首个不匹配处停止；O(l)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有已确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-parser-parseobject-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseObject()#method#mutating func parseObject() throws -> JSONValue`
### JSONValue.Parser.parseObject()（method）
**所属类型：** `JSONValue.Parser`
**完整签名：** `mutating func parseObject() throws -> JSONValue`
**起止行：** 210–231
**访问级别：** internal（未显式声明）
**功能与设计目的：** 解析对象成员。
**输入参数：** 无显式参数；读取当前解析器的 UTF-8 bytes 与游标 i。
**返回值与错误：** 消费 `{`；支持空对象；循环读取字符串 key、冒号和值并写入字典；逗号续读，`}` 结束。
**实现流程：** 消费 `{`；支持空对象；循环读取字符串 key、冒号和值并写入字典；逗号续读，`}` 结束。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseValue()#method#mutating func parseValue() throws -> JSONValue；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseString()#method#mutating func parseString() throws -> String；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseValue()#method#mutating func parseValue() throws -> JSONValue；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.skipWhitespace()#method#mutating func skipWhitespace()
**状态与副作用：** 返回 object；语法/截断报 ParseError。
**并发及生命周期：** 同步 mutating 当前 Parser 值；bytes 与游标 i 随本次解析实例生命周期结束，不共享到其他调用。
**边界条件：** 返回 object；语法/截断报 ParseError。
**算法及性能：** 重复 key 后值覆盖；拒绝尾逗号；平均 O(n)、空间 O(k)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueParseAndSerialize::func testJSONValueParseAndSerialize() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueEscapes::func testJSONValueEscapes() throws`（由 JSONValue.parse 的解析路径进入）；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-parser-parsearray-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseArray()#method#mutating func parseArray() throws -> JSONValue`
### JSONValue.Parser.parseArray()（method）
**所属类型：** `JSONValue.Parser`
**完整签名：** `mutating func parseArray() throws -> JSONValue`
**起止行：** 233–246
**访问级别：** internal（未显式声明）
**功能与设计目的：** 解析数组元素。
**输入参数：** 无显式参数；读取当前解析器的 UTF-8 bytes 与游标 i。
**返回值与错误：** 消费 `[`；支持空数组；循环 parseValue 并 append，逗号续读，`]` 结束。
**实现流程：** 消费 `[`；支持空数组；循环 parseValue 并 append，逗号续读，`]` 结束。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseValue()#method#mutating func parseValue() throws -> JSONValue；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseValue()#method#mutating func parseValue() throws -> JSONValue；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.skipWhitespace()#method#mutating func skipWhitespace()
**状态与副作用：** 返回 array；子解析错误传播。
**并发及生命周期：** 同步 mutating 当前 Parser 值；bytes 与游标 i 随本次解析实例生命周期结束，不共享到其他调用。
**边界条件：** 返回 array；子解析错误传播。
**算法及性能：** 拒绝尾逗号并保留顺序；O(n) 时间/空间。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueParseAndSerialize::func testJSONValueParseAndSerialize() throws`（由 JSONValue.parse 的解析路径进入）；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-parser-parsestring-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseString()#method#mutating func parseString() throws -> String`
### JSONValue.Parser.parseString()（method）
**所属类型：** `JSONValue.Parser`
**完整签名：** `mutating func parseString() throws -> String`
**起止行：** 248–303
**访问级别：** internal（未显式声明）
**功能与设计目的：** 解码 JSON 字符串和转义。
**输入参数：** 无显式参数；读取当前解析器的 UTF-8 bytes 与游标 i。
**返回值与错误：** 扫描结束引号；处理标准转义和四位 Unicode 转义；组合有效代理对；拒绝裸控制 byte。
**实现流程：** 扫描结束引号；处理标准转义和四位 Unicode 转义；组合有效代理对；拒绝裸控制 byte。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseObject()#method#mutating func parseObject() throws -> JSONValue；src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseValue()#method#mutating func parseValue() throws -> JSONValue；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseHex4()#method#mutating func parseHex4() throws -> UInt32
**状态与副作用：** 返回 String；错误转义 badEscape，截断 unexpectedEnd，裸控制字符 unexpectedCharacter。
**并发及生命周期：** 同步 mutating 当前 Parser 值；bytes 与游标 i 随本次解析实例生命周期结束，不共享到其他调用。
**边界条件：** 返回 String；错误转义 badEscape，截断 unexpectedEnd，裸控制字符 unexpectedCharacter。
**算法及性能：** 索引为 byte offset；非法 Unicode scalar 替换为 U+FFFD；O(n) 时间/缓冲。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueParseAndSerialize::func testJSONValueParseAndSerialize() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueRejectsUnescapedControlCharacters::func testJSONValueRejectsUnescapedControlCharacters()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueEscapes::func testJSONValueEscapes() throws`（由 JSONValue.parse 的解析路径进入）；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-parser-parsehex4-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseHex4()#method#mutating func parseHex4() throws -> UInt32`
### JSONValue.Parser.parseHex4()（method）
**所属类型：** `JSONValue.Parser`
**完整签名：** `mutating func parseHex4() throws -> UInt32`
**起止行：** 305–321
**访问级别：** internal（未显式声明）
**功能与设计目的：** 读取四位十六进制转义值。
**输入参数：** 无显式参数；读取当前解析器的 UTF-8 bytes 与游标 i。
**返回值与错误：** 确认四 byte 存在，逐字节识别 0-9/a-f/A-F 并累积 UInt32。
**实现流程：** 确认四 byte 存在，逐字节识别 0-9/a-f/A-F 并累积 UInt32。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseString()#method#mutating func parseString() throws -> String；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 长度不足 unexpectedEnd，非法字符 badEscape。
**并发及生命周期：** 同步 mutating 当前 Parser 值；bytes 与游标 i 随本次解析实例生命周期结束，不共享到其他调用。
**边界条件：** 长度不足 unexpectedEnd，非法字符 badEscape。
**算法及性能：** 固定四次循环，O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueEscapes::func testJSONValueEscapes() throws`（由 JSONValue.parse 的解析路径进入）；本轮未运行 XCTest，执行状态未验证。

<a id="sym-jsonvalue-jsonvalue-parser-parsenumber-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseNumber()#method#mutating func parseNumber() throws -> String`
### JSONValue.Parser.parseNumber()（method）
**所属类型：** `JSONValue.Parser`
**完整签名：** `mutating func parseNumber() throws -> String`
**起止行：** 323–362
**访问级别：** internal（未显式声明）
**功能与设计目的：** 按 JSON number 文法读取原文本。
**输入参数：** 无显式参数；读取当前解析器的 UTF-8 bytes 与游标 i。
**返回值与错误：** 可选负号；解析整数；可选小数和指数且各自要求数字；切出原 byte 区间。
**实现流程：** 可选负号；解析整数；可选小数和指数且各自要求数字；切出原 byte 区间。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.Parser.parseValue()#method#mutating func parseValue() throws -> JSONValue；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 返回原始 String；非法数字报 unexpectedCharacter 或 unexpectedEnd。
**并发及生命周期：** 同步 mutating 当前 Parser 值；bytes 与游标 i 随本次解析实例生命周期结束，不共享到其他调用。
**边界条件：** 返回原始 String；非法数字报 unexpectedCharacter 或 unexpectedEnd。
**算法及性能：** 多余前导零由根值尾随检测拒绝；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueParseAndSerialize::func testJSONValueParseAndSerialize() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONValueRejectsInvalidNumbersAndTrailingContent::func testJSONValueRejectsInvalidNumbersAndTrailingContent()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testJSONIntegerConversionRejectsOutOfRangeNumbers::func testJSONIntegerConversionRejectsOutOfRangeNumbers() throws`（由 JSONValue.parse 的解析路径进入）；本轮未运行 XCTest，执行状态未验证。
