# AppSettings.swift 实现说明

源码：`src/macos/Sources/CuktechTray/Settings/AppSettings.swift`；源码版本：`5ce95d67116dd8ab943c62da124c6caaa9387a89`。

## 文件职责与数据路径

`DeviceProfile` 将 MAC 与 token 文本解析为蓝牙字节；`AppSettings.init(from:)` 为旧配置字段补默认值，并在缺少 devices 数组时尝试迁移旧版顶层 MAC/token。`load()` 读取 `~/Library/Application Support/CuktechTray/config.json`，`save()` 以原子写入保存 JSON，将目录和文件权限分别设为 0700、0600。配置解码和磁盘 I/O 错误通过 `throws` 传播。

## 实现体

<a id="sym-appsettings-deviceprofile-id-getter-sig1"></a>
### <code>DeviceProfile.id</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.id#getter#var id: String { get }
完整签名：`var id: String { get }`；起止行：11–11；访问级别：internal；所属类型：DeviceProfile。
功能与设计目的：以 MAC 字符串作为 Codable/Identifiable 设备资料的身份。
输入参数：无；读取 `mac`。
返回值与错误：String，直接返回 `mac`；无错误。
实现流程：读取存储属性 `mac`。
调用关系：直接调用者 Symbol_ID：未在当前 CSV 中记录；直接被调者 Symbol_ID：无。
状态与副作用：无写入。
并发及生命周期：同步只读；DeviceProfile 为 Sendable 值类型。
边界条件：MAC 格式不在此 getter 校验。
算法及性能：O(1)，不复制或解析内容。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到该 getter 的直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-deviceprofile-displayname-getter-sig1"></a>
### <code>DeviceProfile.displayName</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.displayName#getter#var displayName: String { get }
完整签名：`var displayName: String { get }`；起止行：12–12；访问级别：internal；所属类型：DeviceProfile。
功能与设计目的：为未命名设备提供默认产品名。
输入参数：无；读取 `name`。
返回值与错误：String；`name` 非空时原样返回，否则为 `CUKTECH 10 Ultra`。
实现流程：判断 `name.isEmpty` 并选择名称。
调用关系：直接调用者 Symbol_ID：未在当前 CSV 中记录；直接被调者 Symbol_ID：无。
状态与副作用：无写入。
并发及生命周期：同步只读。
边界条件：仅空字符串触发产品名默认值；不裁剪空白。
算法及性能：O(1) 分支；返回既有字符串或字面值。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到该 getter 的直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-deviceprofile-label-getter-sig1"></a>
### <code>DeviceProfile.label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.label#getter#var label: String { get }
完整签名：`var label: String { get }`；起止行：13–13；访问级别：internal；所属类型：DeviceProfile。
功能与设计目的：组合设备展示名与完整 MAC，供选择界面展示。
输入参数：无；读取 `displayName`、`mac`。
返回值与错误：String，格式为“展示名 · MAC”。
实现流程：插值拼接 `displayName` 和 `mac`。
调用关系：直接调用者 Symbol_ID：未在当前 CSV 中记录；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.displayName#getter#var displayName: String { get }</code>。
状态与副作用：无写入。
并发及生命周期：同步只读。
边界条件：不验证或规范化 MAC。
算法及性能：O(n)，n 为输出字符串长度。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到该 getter 的直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-deviceprofile-shortlabel-getter-sig1"></a>
### <code>DeviceProfile.shortLabel</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.shortLabel#getter#var shortLabel: String { get }
完整签名：`var shortLabel: String { get }`；起止行：14–14；访问级别：internal；所属类型：DeviceProfile。
功能与设计目的：组合展示名和 MAC 末五字符，供紧凑标题使用。
输入参数：无；读取 `displayName`、`mac.suffix(5)`。
返回值与错误：String，格式为“展示名 · MAC 末五字符”。
实现流程：取 MAC 后缀并插值拼接。
调用关系：直接调用者 Symbol_ID：未在当前 CSV 中记录；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.displayName#getter#var displayName: String { get }</code>。
状态与副作用：无写入。
并发及生命周期：同步只读。
边界条件：MAC 短于五字符时由 `suffix(5)` 返回实际可用后缀。
算法及性能：O(5) 后缀读取及 O(n) 字符串拼接。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到该 getter 的直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-deviceprofile-macbytes-getter-sig1"></a>
### <code>DeviceProfile.macBytes</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.macBytes#getter#var macBytes: [UInt8]? { get }
完整签名：`var macBytes: [UInt8]? { get }`；起止行：15–15；访问级别：internal；所属类型：DeviceProfile。
功能与设计目的：将保存的 MAC 文本解析为 6 个字节。
输入参数：无；读取 `mac`。
返回值与错误：[UInt8]?；格式非法或字节数不符返回 nil。
实现流程：移除冒号后调用 `bytes(_:count:)`，目标字节数为 6。
调用关系：直接调用者 Symbol_ID：未在当前 CSV 中记录；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.bytes(_:count:)#method#private static func bytes(_ hex: String, count: Int) -> [UInt8]?</code>。
状态与副作用：无写入；分配解析后的字节数组。
并发及生命周期：同步只读。
边界条件：只删除冒号；其它分隔符不在本属性处理。
算法及性能：O(n)，n 为 MAC 文本长度。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到该 getter 的直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-deviceprofile-tokenbytes-getter-sig1"></a>
### <code>DeviceProfile.tokenBytes</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.tokenBytes#getter#var tokenBytes: [UInt8]? { get }
完整签名：`var tokenBytes: [UInt8]? { get }`；起止行：16–16；访问级别：internal；所属类型：DeviceProfile。
功能与设计目的：将 token 文本解析为 12 个字节。
输入参数：无；读取 `tokenHex`。
返回值与错误：[UInt8]?；格式非法或长度不符返回 nil。
实现流程：裁去首尾空白后调用 `bytes(_:count:)`，目标字节数为 12。
调用关系：直接调用者 Symbol_ID：未在当前 CSV 中记录；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.bytes(_:count:)#method#private static func bytes(_ hex: String, count: Int) -> [UInt8]?</code>。
状态与副作用：无写入；分配解析后的字节数组。
并发及生命周期：同步只读。
边界条件：首尾空白先删除；中间空格不删除。
算法及性能：O(n)，n 为 token 文本长度。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到该 getter 的直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-deviceprofile-normalizedmac-method-sig1"></a>
### <code>DeviceProfile.normalizedMac(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.normalizedMac(_:)#method#static func normalizedMac(_ raw: String) -> String?
完整签名：`static func normalizedMac(_ raw: String) -> String?`；起止行：18–22；访问级别：internal；所属类型：DeviceProfile。
功能与设计目的：校验 MAC 并输出大写、冒号分隔的规范格式。
输入参数：`raw`：原始 MAC 字符串。
返回值与错误：String?；不能解析为 6 字节时返回 nil；不抛错。
实现流程：去首尾空白；删除冒号和连字符；以 `bytes(_:count:)` 校验 6 字节；将各字节格式化为两位大写十六进制并以冒号连接。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.pick(_:)#method#func pick(_ device: MiDevice)</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardModel.submitManual()#method#func submitManual()</code>；<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init(from:)#initializer#public init(from decoder: Decoder) throws</code>。直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.bytes(_:count:)#method#private static func bytes(_ hex: String, count: Int) -> [UInt8]?</code>；闭包见下条。
状态与副作用：无写入；为格式化和拼接创建字符串/数组。
并发及生命周期：同步纯转换。
边界条件：接受冒号、连字符或无分隔符；其它字符、非 12 位十六进制、长度不符返回 nil。
算法及性能：O(n)，对 6 字节数组映射并拼接。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到该实现体的直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-deviceprofile-normalizedmac-closure-return-bytes-hex-count-6-map-closure-sig1"></a>
### <code>DeviceProfile.normalizedMac(_:).closure@return-bytes-hex-count-6-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.normalizedMac(_:).closure@return-bytes-hex-count-6-map#closure#closure($0)#callsite#return bytes(hex, count: 6)?.map
完整签名：`closure($0)`；源码闭包类型：`(UInt8) -> String`；起止行：21–21；访问级别：internal；所属类型/上下文：DeviceProfile.normalizedMac(_:).
功能与设计目的：把解析后的每个 MAC 字节格式化成两位大写十六进制。
输入参数：单个 UInt8 字节。
返回值与错误：String；不抛错。
实现流程：对字节执行 `%02X` 格式化，再由父方法用冒号连接。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.normalizedMac(_:)#method#static func normalizedMac(_ raw: String) -> String?</code>；直接被调者 Symbol_ID：未记录；框架动态调用：Swift 集合 `map` 同步逐项调用。
状态与副作用：无写入。
并发及生命周期：同步、非逃逸集合闭包。
边界条件：输入数组由 bytes 校验为 6 个元素。
算法及性能：6 次固定格式化，额外输出数组 O(6)。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到直接测试；验证状态：本轮未执行测试或构建。
父实现体：DeviceProfile.normalizedMac(_:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.normalizedMac(_:)#method#static func normalizedMac(_ raw: String) -> String?</code>。
语法位置：`return bytes(hex, count: 6)?.map`；源码定位 L21。
触发条件：`bytes` 返回非 nil 时由 Optional.map 同步调用。
捕获值：无外层局部值；使用闭包输入字节。
输入输出与状态变化：输入一个 UInt8；返回格式化 String；不改变外部状态。

<a id="sym-appsettings-deviceprofile-bytes-count-method-sig1"></a>
### <code>DeviceProfile.bytes(_:count:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.bytes(_:count:)#method#private static func bytes(_ hex: String, count: Int) -> [UInt8]?
完整签名：`private static func bytes(_ hex: String, count: Int) -> [UInt8]?`；起止行：24–33；访问级别：private；所属类型：DeviceProfile。
功能与设计目的：把指定长度的纯十六进制文本解码为字节数组。
输入参数：`hex`：不含分隔符的十六进制文本；`count`：期望字节数。
返回值与错误：[UInt8]?；长度、字符或解码数目不符返回 nil；不抛错。
实现流程：生成 UTF-8 字节；要求长度等于 `count * 2` 且每字符属于 0–9/A–F/a–f；按步长 2 解码为 UInt8；仅在解码数等于 count 时返回数组。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.macBytes#getter#var macBytes: [UInt8]? { get }</code>；<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.normalizedMac(_:)#method#static func normalizedMac(_ raw: String) -> String?</code>；<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.tokenBytes#getter#var tokenBytes: [UInt8]? { get }</code>。直接被调者 Symbol_ID：以下两个校验/解码闭包。
状态与副作用：只读字符串并创建 UTF-8 字符数组、配对字节和输出数组。
并发及生命周期：同步纯转换。
边界条件：count 为负或长度非 2×count 时字符数条件失败；非法字符返回 nil。
算法及性能：O(n)，n=2×count；输出空间 O(count)。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到该方法的直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-deviceprofile-bytes-count-closure-chars-allsatisfy-closure-sig1"></a>
### <code>DeviceProfile.bytes(_:count:).closure@chars-allsatisfy</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.bytes(_:count:).closure@chars-allsatisfy#closure#closure($0)#callsite#chars.allSatisfy(
完整签名：`closure($0)`；源码闭包类型：`(UInt8) -> Bool`；起止行：27–27；访问级别：private；所属类型/上下文：DeviceProfile.bytes(_:count:).
功能与设计目的：确认 UTF-8 字节均为十六进制数字或字母。
输入参数：单个字符字节。
返回值与错误：Bool；字符位于数字、大写 A–F 或小写 a–f 区间时为 true。
实现流程：依序执行三个闭区间成员测试；首个 false 使 allSatisfy 返回 false。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.bytes(_:count:)#method#private static func bytes(_ hex: String, count: Int) -> [UInt8]?</code>；直接被调者 Symbol_ID：无；框架动态调用：Swift 集合 allSatisfy 同步逐项调用。
状态与副作用：无写入。
并发及生命周期：同步、非逃逸闭包。
边界条件：前置长度条件通过后才遍历字符。
算法及性能：最坏 O(n)，遇到非法字符可提前结束；额外空间 O(1)。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到直接测试；验证状态：本轮未执行测试或构建。
父实现体：DeviceProfile.bytes(_:count:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.bytes(_:count:)#method#private static func bytes(_ hex: String, count: Int) -> [UInt8]?</code>。
语法位置：`chars.allSatisfy`；源码定位 L27。
触发条件：长度校验通过后执行。
捕获值：无外层局部值。
输入输出与状态变化：输入单个 UInt8；返回合法字符判定；不改变状态。

<a id="sym-appsettings-deviceprofile-bytes-count-closure-let-pairs-stride-from-0-to-chars-count-by-2-compactmap-closure-sig1"></a>
### <code>DeviceProfile.bytes(_:count:).closure@let-pairs-stride-from-0-to-chars-count-by-2-compactMap</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.bytes(_:count:).closure@let-pairs-stride-from-0-to-chars-count-by-2-compactmap#closure#closure($0)#callsite#let pairs = stride(from: 0, to: chars.count, by: 2).compactMap
完整签名：`closure($0)`；源码闭包类型：`(Int) -> UInt8?`；起止行：29–31；访问级别：private；所属类型/上下文：DeviceProfile.bytes(_:count:).
功能与设计目的：将每对十六进制字符转成一个 UInt8。
输入参数：当前偶数偏移量。
返回值与错误：UInt8?；radix 16 解码失败时该元素被 compactMap 丢弃。
实现流程：从 chars 取偏移量及下一字节构成的二字符切片；解码为 UTF-8 字符串；以 radix 16 初始化 UInt8。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.bytes(_:count:)#method#private static func bytes(_ hex: String, count: Int) -> [UInt8]?</code>；直接被调者 Symbol_ID：未记录；框架动态调用：Swift compactMap 同步逐项调用。
状态与副作用：只读 chars；生成 pairs 数组。
并发及生命周期：同步、非逃逸闭包。
边界条件：前置字符校验确保 ASCII 十六进制字符；range 的下一位由偶数步长及总长度保证。
算法及性能：O(count) 时间与 O(count) 输出空间。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到直接测试；验证状态：本轮未执行测试或构建。
父实现体：DeviceProfile.bytes(_:count:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.bytes(_:count:)#method#private static func bytes(_ hex: String, count: Int) -> [UInt8]?</code>。
语法位置：`stride(...).compactMap`；源码定位 L29–L31。
触发条件：完成长度/字符校验后，对每个偶数偏移调用。
捕获值：chars。
输入输出与状态变化：输入字符偏移量；返回可选 UInt8；不改变外部状态。

<a id="sym-appsettings-appsettings-init-initializer-sig1"></a>
### <code>AppSettings.init()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init()#initializer#public init()
完整签名：`public init()`；起止行：71–71；访问级别：public；所属类型：AppSettings。
功能与设计目的：创建采用属性声明默认值的空 AppSettings。
输入参数：无。
返回值与错误：初始化 AppSettings；不抛错。
实现流程：空初始化器；所有 stored properties 使用声明默认值。
调用关系：直接调用者 Symbol_ID：索引未记录；外部调用点未在本范围逐一确认；直接被调者 Symbol_ID：无。
状态与副作用：建立值类型字段；不访问磁盘。
并发及生命周期：同步初始化；AppSettings 符合 Sendable。
边界条件：默认 pollInterval=2、chartSeconds=60、privacyAccepted=false、fixedMenuBarWidth=true、glassPanel=false 等由属性声明给定。
算法及性能：O(字段数)，固定字段初始化。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到该初始化器的直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-appsettings-init-from-initializer-sig1"></a>
### <code>AppSettings.init(from:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init(from:)#initializer#public init(from decoder: Decoder) throws
完整签名：`public init(from decoder: Decoder) throws`；起止行：82–111；访问级别：public；所属类型：AppSettings。
功能与设计目的：兼容缺字段旧配置并校验本地范围、设备引用和时钟规则。
输入参数：`decoder`：Codable 解码器。
返回值与错误：初始化 AppSettings；容器创建或字段类型不匹配的 DecodingError 通过 throws 传播；缺失字段使用默认值。
实现流程：取得 keyed container；逐项解码默认字段；pollInterval 限制在 0.5...10、chartSeconds 限制在 10...1800；优先读取非空 devices，否则将有效旧版顶层 MAC/token 转为一个 DeviceProfile；读取 selectedDevice；保留设备存在且端口为 nil 或 1...4 的 clockRules。
调用关系：直接调用者 Symbol_ID：未由当前 CSV 记录；系统 JSONDecoder 按 Codable 动态调用；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init(from:).closure@filter#closure#closure(rule)#callsite#.filter</code>；<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#DeviceProfile.normalizedMac(_:)#method#static func normalizedMac(_ raw: String) -> String?</code>。
状态与副作用：仅初始化字段；不写配置文件。
并发及生命周期：同步解码；由 JSONDecoder 生命周期调用。
边界条件：缺字段回落各自默认值；空/缺 devices 时才尝试 legacy MAC/token；无效设备或越界 port 的 clockRules 被过滤。
算法及性能：字段数固定；clockRules×devices 过滤为 O(r×d)，另有一次 legacy MAC 解析。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到 AppSettings 解码器的直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-appsettings-init-from-closure-filter-closure-sig1"></a>
### <code>AppSettings.init(from:).closure@filter</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init(from:).closure@filter#closure#closure(rule)#callsite#.filter
完整签名：`closure(rule)`；源码闭包类型：`(ClockRule) -> Bool`；起止行：109–110；访问级别：public；所属类型/上下文：AppSettings.init(from:)。
功能与设计目的：清除未引用有效设备或端口越界的定时规则。
输入参数：一条 ClockRule。
返回值与错误：Bool；设备存在且端口为 nil 或属于 1...4 时保留。
实现流程：先在 devices 中查找 id 等于 rule.device 的 profile；再对可选 rule.port 验证有效范围。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init(from:)#initializer#public init(from decoder: Decoder) throws</code>；直接被调者 Symbol_ID：下一条 contains 闭包与 rule.port.map 闭包；框架动态调用：Swift Array.filter 同步调用。
状态与副作用：构造新的 clockRules 数组，不改输入规则。
并发及生命周期：同步、非逃逸闭包。
边界条件：nil port 代表全部口并通过端口条件。
算法及性能：外层规则数 r、设备数 d 时最坏 O(r×d)。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到 AppSettings 解码器直接测试；验证状态：本轮未执行测试或构建。
父实现体：AppSettings.init(from:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init(from:)#initializer#public init(from decoder: Decoder) throws</code>。
语法位置：`clockRules = ... .filter`；源码定位 L109–L110。
触发条件：每次成功解码 clockRules 后，对每条规则同步调用。
捕获值：devices。
输入输出与状态变化：输入 ClockRule；返回保留判定；仅影响新建的 clockRules 数组。

<a id="sym-appsettings-appsettings-init-from-closure-filter-closure-filter-rule-in-devices-contains-where-closure-sig1"></a>
### <code>AppSettings.init(from:).closure@filter.closure@filter-rule-in-devices-contains-where</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init(from:).closure@filter.closure@filter-rule-in-devices-contains-where#closure#closure($0)#callsite#.filter { rule in devices.contains(where:
完整签名：`closure($0)`；源码闭包类型：`(DeviceProfile) -> Bool`；起止行：109–109；访问级别：public；所属类型/上下文：AppSettings.init(from:).closure@filter。
功能与设计目的：判断某条时钟规则引用的设备是否仍存在。
输入参数：一个 DeviceProfile。
返回值与错误：Bool；profile.id 与外层 rule.device 相同时为 true。
实现流程：比较设备 ID 和规则 device 字段。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init(from:).closure@filter#closure#closure(rule)#callsite#.filter</code>；直接被调者 Symbol_ID：无；框架动态调用：Swift Array.contains(where:) 同步调用。
状态与副作用：无写入。
并发及生命周期：同步、非逃逸闭包。
边界条件：找到首个匹配设备后 contains(where:) 可提前结束。
算法及性能：每条规则最坏 O(d)，其中 d 为设备数。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到 AppSettings 解码器直接测试；验证状态：本轮未执行测试或构建。
父实现体：AppSettings.init(from:).closure@filter；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init(from:).closure@filter#closure#closure(rule)#callsite#.filter</code>。
语法位置：`devices.contains(where:)`；源码定位 L109。
触发条件：外层规则筛选时逐个 profile 查询。
捕获值：rule.device。
输入输出与状态变化：输入 DeviceProfile；返回 id 匹配结果；不改状态。

<a id="sym-appsettings-appsettings-init-from-closure-filter-closure-rule-port-map-closure-sig1"></a>
### <code>AppSettings.init(from:).closure@filter.closure@rule-port-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init(from:).closure@filter.closure@rule-port-map#closure#closure($0)#callsite#(rule.port.map
完整签名：`closure($0)`；源码闭包类型：`(Int) -> Bool`；起止行：110–110；访问级别：public；所属类型/上下文：AppSettings.init(from:).closure@filter。
功能与设计目的：验证非 nil 的时钟规则端口处于 1...4。
输入参数：端口编号 Int。
返回值与错误：Bool；闭区间 1...4 内为 true。
实现流程：以 `contains` 判断端口是否在 1...4。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init(from:).closure@filter#closure#closure(rule)#callsite#.filter</code>；直接被调者 Symbol_ID：无；框架动态调用：Optional.map 对非 nil 值同步调用。
状态与副作用：无写入。
并发及生命周期：同步、非逃逸闭包。
边界条件：nil port 由外层 `?? true` 保留。
算法及性能：O(1) 区间成员测试。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到 AppSettings 解码器直接测试；验证状态：本轮未执行测试或构建。
父实现体：AppSettings.init(from:).closure@filter；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init(from:).closure@filter#closure#closure(rule)#callsite#.filter</code>。
语法位置：`rule.port.map`；源码定位 L110。
触发条件：rule.port 非 nil 时由 Optional.map 同步调用。
捕获值：无外层值；只读取输入端口。
输入输出与状态变化：输入 Int；返回范围判定；不改状态。

<a id="sym-appsettings-appsettings-directory-getter-sig1"></a>
### <code>AppSettings.directory</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.directory#getter#public static var directory: URL { get }
完整签名：`public static var directory: URL { get }`；起止行：113–116；访问级别：public；所属类型：AppSettings。
功能与设计目的：定位当前用户的 CuktechTray Application Support 目录。
输入参数：无。
返回值与错误：URL；不访问磁盘、不抛错。
实现流程：取 FileManager 当前用户 home，追加 `Library/Application Support/CuktechTray` 并标记为目录。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.fileURL#getter#public static var fileURL: URL { get }</code>；<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.save()#method#public func save() throws</code>。
状态与副作用：无；仅构造 URL 值。
并发及生命周期：同步静态计算属性。
边界条件：不创建目录；用户 home 由 Foundation 提供。
算法及性能：固定两段路径拼接，O(1)。
需求及验证证据：需求编号：R-15；测试证据：未找到直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-appsettings-fileurl-getter-sig1"></a>
### <code>AppSettings.fileURL</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.fileURL#getter#public static var fileURL: URL { get }
完整签名：`public static var fileURL: URL { get }`；起止行：118–118；访问级别：public；所属类型：AppSettings。
功能与设计目的：派生配置 JSON 文件 URL。
输入参数：无。
返回值与错误：URL；不抛错。
实现流程：在 directory 后追加 `config.json`。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.load()#method#public static func load() throws -> AppSettings</code>；<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.save()#method#public func save() throws</code>。直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.directory#getter#public static var directory: URL { get }</code>。
状态与副作用：无；不验证文件是否存在。
并发及生命周期：同步静态计算属性。
边界条件：文件存在性由 load 检查，写入由 save 执行。
算法及性能：固定路径追加，O(1)。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-appsettings-logurl-getter-sig1"></a>
### <code>AppSettings.logURL</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.logURL#getter#public static var logURL: URL { get }
完整签名：`public static var logURL: URL { get }`；起止行：119–119；访问级别：public；所属类型：AppSettings。
功能与设计目的：派生日志文件 URL。
输入参数：无。
返回值与错误：URL；不抛错。
实现流程：在 directory 后追加 `tray.log`。
调用关系：直接调用者 Symbol_ID：当前索引未记录；源码内调用点未逐一确认。直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.directory#getter#public static var directory: URL { get }</code>。
状态与副作用：无；不创建文件或目录。
并发及生命周期：同步静态计算属性。
边界条件：日志文件实际创建由 LogFile 调用方负责。
算法及性能：固定路径追加，O(1)。
需求及验证证据：需求编号：未由索引关联；测试证据：未找到直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-appsettings-load-method-sig1"></a>
### <code>AppSettings.load()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.load()#method#public static func load() throws -> AppSettings
完整签名：`public static func load() throws -> AppSettings`；起止行：121–124；访问级别：public；所属类型：AppSettings。
功能与设计目的：从 config.json 加载设置，不存在时返回默认配置。
输入参数：无。
返回值与错误：AppSettings；Data 读取或 JSON 解码错误通过 throws 传播。
实现流程：检查 fileURL.path 是否存在；不存在则调用默认初始化器；存在则读取 Data 并交给 JSONDecoder 解码。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/App/CukControlApp.swift#AppDelegate.applicationDidFinishLaunching(_:)#method#func applicationDidFinishLaunching(_ notification: Notification)</code>。直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.fileURL#getter#public static var fileURL: URL { get }</code>；<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init()#initializer#public init()</code>；<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.init(from:)#initializer#public init(from decoder: Decoder) throws</code>。
状态与副作用：读配置文件；不写文件。
并发及生命周期：同步文件 I/O 与 JSON 解码。
边界条件：仅文件不存在时返回默认值；已存在但无效的文件错误向调用者抛出。
算法及性能：时间/内存随 JSON 字节数和字段数增长；具体耗时未实测。
需求及验证证据：需求编号：R-15；测试证据：未找到 AppSettings.load 的直接测试；验证状态：本轮未执行测试或构建。

<a id="sym-appsettings-appsettings-save-method-sig1"></a>
### <code>AppSettings.save()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.save()#method#public func save() throws
完整签名：`public func save() throws`；起止行：126–141；访问级别：public；所属类型：AppSettings。
功能与设计目的：将当前设置以兼容旧字段的 JSON 写入用户配置目录。
输入参数：无；读取 self。
返回值与错误：Void；目录创建、属性设置、编码或写入失败通过 throws 传播。
实现流程：创建目录并设 0700；配置 prettyPrinted/sortedKeys；复制 self；若 devices 非空则将首个设备的 MAC/token/peripheralId 同步到旧版顶层字段；编码后原子写入 fileURL；最后将配置文件权限设 0600。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.saveSettings(_:)#method#func saveSettings(_ change: (inout AppSettings) -> Void) throws</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.directory#getter#public static var directory: URL { get }</code>；<code>src/macos/Sources/CuktechTray/Settings/AppSettings.swift#AppSettings.fileURL#getter#public static var fileURL: URL { get }</code>。
状态与副作用：创建/更新配置目录和 config.json；修改目录/文件 POSIX 权限；不修改当前值类型实例。
并发及生命周期：同步文件系统与 JSON 编码调用；无 actor/任务隔离。
边界条件：兼容旧字段仅在 devices.first 存在时更新；空 devices 时保留 self 的旧字段。
算法及性能：编码时间和内存随配置大小增长；写入采用 `.atomic`；耗时未实测。
需求及验证证据：需求编号：R-15；测试证据：未找到 AppSettings.save 的直接测试；验证状态：本轮未执行测试或构建。
