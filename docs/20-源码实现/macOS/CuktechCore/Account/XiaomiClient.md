# XiaomiClient.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`  
源码路径：`src/macos/Sources/CuktechCore/Account/XiaomiClient.swift`

## 类型与属性

| 类型 | 属性与常量 |
| --- | --- |
| `QrTicket` | `qrImageURL`, `pollURL`, `loginURL`, `ttl` |
| `LoginResult` | `userId`, `ssecurity`, `serviceToken`, `region` |
| `MiDevice` | `did`, `name`, `model`, `mac`, `tokenHex`, `tokenSource`, `isCuktech`, `isOnline`, `id`, `hasToken`, `summary` |
| `XiaomiError` | `network`, `http`, `badResponse`, `api`, `qrExpired`, `login`, `description` |
| `XiaomiClient` | `targetProductID`, `regionOrder`, `loginEndpoint`, `cuktechHints`, `bleHints`, `homeRoomData`; `userId`, `ssecurity`, `serviceToken`, `server`, `lastError`, `location`, `cookies`; `transport`, `agent`, `deviceId`, `logger`; `isLoggedIn` |
| `RawDevice` | `dev`, `did`, `isCuktech`, `looksBle` |

XiaomiClient 为 actor。cookies 与扫码 location 只保留在内存；网络请求通过注入的 HTTPTransport，日志通过 `@Sendable` logger 输出。Static 解析辅助实现列在本文件条目中。

## 实现体

<a id="sym-xiaomiclient-qrticket-init-qrimageurl-pollurl-loginurl-ttl-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#QrTicket.init(qrImageURL:pollURL:loginURL:ttl:)#initializer#public init(qrImageURL: String, pollURL: String, loginURL: String?, ttl: TimeInterval)`
### QrTicket.init(qrImageURL:pollURL:loginURL:ttl:)（initializer）
**所属类型：** `QrTicket`
**完整签名：** `public init(qrImageURL: String, pollURL: String, loginURL: String?, ttl: TimeInterval)`
**起止行：** 15–20
**访问级别：** public
**功能与设计目的：** 保存扫码票据 URL 与 TTL。
**输入参数：** qrImageURL: String, pollURL: String, loginURL: String?, ttl: TimeInterval
**返回值与错误：** 逐项赋值。
**实现流程：** 逐项赋值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只初始化值。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 无校验；O(1)。
**算法及性能：** 无校验；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-loginresult-init-userid-ssecurity-servicetoken-region-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#LoginResult.init(userId:ssecurity:serviceToken:region:)#initializer#public init(userId: String, ssecurity: String, serviceToken: String, region: String?)`
### LoginResult.init(userId:ssecurity:serviceToken:region:)（initializer）
**所属类型：** `LoginResult`
**完整签名：** `public init(userId: String, ssecurity: String, serviceToken: String, region: String?)`
**起止行：** 30–35
**访问级别：** public
**功能与设计目的：** 保存登录凭据。
**输入参数：** userId: String, ssecurity: String, serviceToken: String, region: String?
**返回值与错误：** 逐项赋值。
**实现流程：** 逐项赋值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只初始化值，含敏感 serviceToken。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 不校验凭据；O(1)。
**算法及性能：** 不校验凭据；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-midevice-init-did-name-model-mac-tokenhex-tokensource-iscuktech-isonline-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#MiDevice.init(did:name:model:mac:tokenHex:tokenSource:isCuktech:isOnline:)#initializer#public init(did: String, name: String, model: String, mac: String, tokenHex: String?, tokenSource: String, isCuktech: Bool, isOnline: Bool)`
### MiDevice.init(did:name:model:mac:tokenHex:tokenSource:isCuktech:isOnline:)（initializer）
**所属类型：** `MiDevice`
**完整签名：** `public init(did: String, name: String, model: String, mac: String, tokenHex: String?, tokenSource: String, isCuktech: Bool, isOnline: Bool)`
**起止行：** 49–59
**访问级别：** public
**功能与设计目的：** 建立设备与 BLE 凭据模型。
**输入参数：** did: String, name: String, model: String, mac: String, tokenHex: String?, tokenSource: String, isCuktech: Bool, isOnline: Bool
**返回值与错误：** 逐项赋值。
**实现流程：** 逐项赋值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只初始化值。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** token 合法性由 hasToken 判断；O(1)。
**算法及性能：** token 合法性由 hasToken 判断；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-midevice-id-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#MiDevice.id#getter#public var id: String { get }`
### MiDevice.id（getter）
**所属类型：** `MiDevice`
**完整签名：** `public var id: String { get }`
**起止行：** 61–61
**访问级别：** public
**功能与设计目的：** 以 did 作为 Identifiable 标识。
**输入参数：** 无显式参数；读取 self 或 actor 状态
**返回值与错误：** 返回 did。
**实现流程：** 返回 did。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** O(1)。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-midevice-hastoken-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#MiDevice.hasToken#getter#public var hasToken: Bool { get }`
### MiDevice.hasToken（getter）
**所属类型：** `MiDevice`
**完整签名：** `public var hasToken: Bool { get }`
**起止行：** 63–63
**访问级别：** public
**功能与设计目的：** 判断 tokenHex 长度是否 24。
**输入参数：** 无显式参数；读取 self 或 actor 状态
**返回值与错误：** 可选链取 count 并比较。
**实现流程：** 可选链取 count 并比较。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 只看字符数，不验证 hex；O(1)。
**算法及性能：** 只看字符数，不验证 hex；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-midevice-summary-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#MiDevice.summary#getter#public var summary: String { get }`
### MiDevice.summary（getter）
**所属类型：** `MiDevice`
**完整签名：** `public var summary: String { get }`
**起止行：** 64–70
**访问级别：** public
**功能与设计目的：** 生成人类可读摘要。
**输入参数：** 无显式参数；读取 self 或 actor 状态
**返回值与错误：** 依序加入非空 model/did、酷态科标记，以 · 拼接。
**实现流程：** 依序加入非空 model/did、酷态科标记，以 · 拼接。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 临时数组/字符串。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 可能为空；O(m)。
**算法及性能：** 可能为空；O(m)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomierror-description-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiError.description#getter#public var description: String { get }`
### XiaomiError.description（getter）
**所属类型：** `XiaomiError`
**完整签名：** `public var description: String { get }`
**起止行：** 81–90
**访问级别：** public
**功能与设计目的：** 将错误 case 转为中文说明。
**输入参数：** 无显式参数；读取 self 或 actor 状态
**返回值与错误：** 按 case 格式化关联值或固定文本。
**实现流程：** 按 case 格式化关联值或固定文本。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 无恢复逻辑；O(1) 加输出长度。
**算法及性能：** 无恢复逻辑；O(1) 加输出长度。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-serverurl-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.serverURL(_:)#method#public static func serverURL(_ region: String) -> String`
### XiaomiClient.serverURL(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `public static func serverURL(_ region: String) -> String`
**起止行：** 107–109
**访问级别：** public
**功能与设计目的：** 生成区域 API 根地址。
**输入参数：** _ region: String
**返回值与错误：** cn 返回固定域名，否则插入 region 子域。
**实现流程：** cn 返回固定域名，否则插入 region 子域。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 静态同步辅助实现。
**边界条件：** 不校验 region；O(n)。
**算法及性能：** 不校验 region；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-init-transport-agent-deviceid-logger-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.init(transport:agent:deviceId:logger:)#initializer#public init( transport: HTTPTransport = URLSessionTransport(), agent: String = MiCrypto.generateAgent(), deviceId: String = MiCrypto.generateDeviceId(), logger: @escaping @Sendable (String) -> Void = { _ in } )`
### XiaomiClient.init(transport:agent:deviceId:logger:)（initializer）
**所属类型：** `XiaomiClient`
**完整签名：** `public init( transport: HTTPTransport = URLSessionTransport(), agent: String = MiCrypto.generateAgent(), deviceId: String = MiCrypto.generateDeviceId(), logger: @escaping @Sendable (String) -> Void = { _ in } )`
**起止行：** 134–144
**访问级别：** public
**功能与设计目的：** 注入传输、UA、设备 ID 和 logger。
**输入参数：**  transport: HTTPTransport = URLSessionTransport(), agent: String = MiCrypto.generateAgent(), deviceId: String = MiCrypto.generateDeviceId(), logger: @escaping @Sendable (String) -> Void = { _ in } 
**返回值与错误：** 保存参数；默认值创建 transport 和随机身份串。
**实现流程：** 保存参数；默认值创建 transport 和随机身份串。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 初始化 actor。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 状态 actor 隔离；同步初始化。
**算法及性能：** 状态 actor 隔离；同步初始化。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-isloggedin-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isLoggedIn#getter#public var isLoggedIn: Bool { get }`
### XiaomiClient.isLoggedIn（getter）
**所属类型：** `XiaomiClient`
**完整签名：** `public var isLoggedIn: Bool { get }`
**起止行：** 146–148
**访问级别：** public
**功能与设计目的：** 合取检查 userId/ssecurity/serviceToken 是否有效。
**输入参数：** 无显式参数；读取 self 或 actor 状态
**返回值与错误：** 调用 hasValue 三次。
**实现流程：** 调用 hasValue 三次。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.hasValue(_:)#method#static func hasValue(_ value: String?) -> Bool
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 空、0、false 视为无值；O(1)。
**算法及性能：** 空、0、false 视为无值；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-log-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)`
### XiaomiClient.log(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `private func log(_ text: String)`
**起止行：** 150–152
**访问级别：** private
**功能与设计目的：** 添加 [mi] 前缀并调用 logger。
**输入参数：** _ text: String
**返回值与错误：** 拼接后同步调用闭包。
**实现流程：** 拼接后同步调用闭包。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.buildDevice(_:region:)#method#private func buildDevice(_ raw: RawDevice, region: String) async -> MiDevice；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.collectDevices(region:homes:)#method#private func collectDevices(region: String, homes: JSONValue) async throws -> [RawDevice]；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.downloadQrImage(_:)#method#public func downloadQrImage(_ ticket: QrTicket) async throws -> Data；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.fetchBeaconKeyToken(region:did:)#method#public func fetchBeaconKeyToken(region: String, did: String) async throws -> String?；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.finishLogin(_:)#method#private func finishLogin(_ fields: [String: String]) async throws -> LoginResult；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.followLocation(_:)#method#private func followLocation(_ start: String) async throws -> (status: Int, token: String)；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.loadSession(from:)#method#public func loadSession(from url: URL) throws；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.pickRegion()#method#private func pickRegion() async throws -> (region: String, homes: JSONValue)?；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.requestQr()#method#public func requestQr() async throws -> QrTicket；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.saveSession(to:)#method#public func saveSession(to url: URL) throws；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.waitForScan(_:)#method#public func waitForScan(_ ticket: QrTicket) async throws -> LoginResult；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** logger 副作用。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 由注入闭包决定。
**算法及性能：** 由注入闭包决定。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testLoginThenListDevices::func testLoginThenListDevices() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-send-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.send(_:)#method#private func send(_ request: HTTPRequest) async throws -> HTTPResponse`
### XiaomiClient.send(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `private func send(_ request: HTTPRequest) async throws -> HTTPResponse`
**起止行：** 156–174
**访问级别：** private
**功能与设计目的：** 发送请求并归一化错误、记录 Cookie。
**输入参数：** _ request: HTTPRequest
**返回值与错误：** await transport.send；取消/XiaomiError 原样传播；其他错误转取消或 network；记录非空 Cookie。
**实现流程：** await transport.send；取消/XiaomiError 原样传播；其他错误转取消或 network；记录非空 Cookie。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.downloadQrImage(_:)#method#public func downloadQrImage(_ ticket: QrTicket) async throws -> Data；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.followLocation(_:)#method#private func followLocation(_ start: String) async throws -> (status: Int, token: String)；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.requestQr()#method#public func requestQr() async throws -> QrTicket；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.waitForScan(_:)#method#public func waitForScan(_ ticket: QrTicket) async throws -> LoginResult；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 更新 actor cookies。
**并发及生命周期：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。
**边界条件：** 不解释 HTTP 状态；空 Cookie 忽略。
**算法及性能：** 不解释 HTTP 状态；空 Cookie 忽略。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-cookie-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.cookie(_:)#method#private func cookie(_ name: String) -> String?`
### XiaomiClient.cookie(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `private func cookie(_ name: String) -> String?`
**起止行：** 176–179
**访问级别：** private
**功能与设计目的：** 读取非空 Cookie。
**输入参数：** _ name: String
**返回值与错误：** 按名称查字典，过滤空串。
**实现流程：** 按名称查字典，过滤空串。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.finishLogin(_:)#method#private func finishLogin(_ fields: [String: String]) async throws -> LoginResult；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.followLocation(_:)#method#private func followLocation(_ start: String) async throws -> (status: Int, token: String)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 缺失/空值 nil。
**算法及性能：** 缺失/空值 nil。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-cookieheader-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.cookieHeader()#method#private func cookieHeader() -> String`
### XiaomiClient.cookieHeader()（method）
**所属类型：** `XiaomiClient`
**完整签名：** `private func cookieHeader() -> String`
**起止行：** 182–187
**访问级别：** private
**功能与设计目的：** 构造固定顺序 Cookie 头。
**输入参数：** 无显式参数；读取 self 或 actor 状态
**返回值与错误：** 读 userId/serviceToken，缺失按空串，拼协议字段。
**实现流程：** 读 userId/serviceToken，缺失按空串，拼协议字段。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只读 actor 状态。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 不转义字段值。
**算法及性能：** 不转义字段值。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-escape-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.escape(_:)#method#static func escape(_ value: String) -> String`
### XiaomiClient.escape(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `static func escape(_ value: String) -> String`
**起止行：** 189–192
**访问级别：** internal（未显式声明）
**功能与设计目的：** 百分号编码查询值。
**输入参数：** _ value: String
**返回值与错误：** 调用 addingPercentEncoding，失败时原样返回。
**实现流程：** 调用 addingPercentEncoding，失败时原样返回。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.buildQrRequestURL(millis:)#method#public static func buildQrRequestURL(millis: Int64) -> String；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 静态同步辅助实现。
**边界条件：** 失败回原值；O(n)。
**算法及性能：** 失败回原值；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testEscapeMatchesUriEscapeDataString::func testEscapeMatchesUriEscapeDataString()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-buildqrrequesturl-millis-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.buildQrRequestURL(millis:)#method#public static func buildQrRequestURL(millis: Int64) -> String`
### XiaomiClient.buildQrRequestURL(millis:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `public static func buildQrRequestURL(millis: Int64) -> String`
**起止行：** 197–211
**访问级别：** public
**功能与设计目的：** 构造扫码 URL。
**输入参数：** millis: Int64
**返回值与错误：** 固定次序追加并编码二维码参数，含双重编码 qs 与毫秒时间戳。
**实现流程：** 固定次序追加并编码二维码参数，含双重编码 qs 与毫秒时间戳。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.requestQr()#method#public func requestQr() async throws -> QrTicket；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.escape(_:)#method#static func escape(_ value: String) -> String
**状态与副作用：** 修改局部 url。
**并发及生命周期：** 静态同步辅助实现。
**边界条件：** qs 编码形式固定；O(n)。
**算法及性能：** qs 编码形式固定；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testQRRequestURLHasDoubleEncodedQs::func testQRRequestURLHasDoubleEncodedQs()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-buildqrrequesturl-millis-append-nested-function-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.buildQrRequestURL(millis:).append(_:_:)#nested_function#func append(_ name: String, _ value: String)`
### XiaomiClient.buildQrRequestURL(millis:).append(_:_:)（nested_function）
**所属类型：** `XiaomiClient.buildQrRequestURL(millis:)`
**完整签名：** `func append(_ name: String, _ value: String)`
**起止行：** 199–201
**访问级别：** 局部函数/清理体，仅在父实现体作用域可见
**功能与设计目的：** 追加查询项。
**输入参数：** _ name: String, _ value: String
**返回值与错误：** 按问号状态选 ?/&，编码 name/value 后拼接。
**实现流程：** 按问号状态选 ?/&，编码 name/value 后拼接。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.buildQrRequestURL(millis:)#method#public static func buildQrRequestURL(millis: Int64) -> String；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 捕获并更新外层 url。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 顺序由调用点决定。
**算法及性能：** 顺序由调用点决定。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testLoginThenListDevices::func testLoginThenListDevices() async throws`；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.buildQrRequestURL(millis:)#method#public static func buildQrRequestURL(millis: Int64) -> String`
**语法位置：** `append(_:_:)`
**触发条件：** buildQrRequestURL 逐参数追加时。
**捕获值：** 局部 URL（可变捕获）。
**闭包输入输出：** _ name: String, _ value: String → Void (implicit)。
**闭包状态变化：** 修改外层 URL。

<a id="sym-xiaomiclient-xiaomiclient-requestqr-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.requestQr()#method#public func requestQr() async throws -> QrTicket`
### XiaomiClient.requestQr()（method）
**所属类型：** `XiaomiClient`
**完整签名：** `public func requestQr() async throws -> QrTicket`
**起止行：** 213–229
**访问级别：** public
**功能与设计目的：** 申请扫码票据。
**输入参数：** 无显式参数；读取 self 或 actor 状态
**返回值与错误：** 生成/校验 URL、GET、要求 200、解析 qr/lp、解析 TTL 并构造结果。
**实现流程：** 生成/校验 URL、GET、要求 200、解析 qr/lp、解析 TTL 并构造结果。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.buildQrRequestURL(millis:)#method#public static func buildQrRequestURL(millis: Int64) -> String；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFlatJson(_:)#method#static func parseFlatJson(_ text: String) -> [String: String]；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseTTL(_:)#method#static func parseTTL(_ raw: String?) -> TimeInterval；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.send(_:)#method#private func send(_ request: HTTPRequest) async throws -> HTTPResponse
**状态与副作用：** 网络、Cookie、日志。
**并发及生命周期：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。
**边界条件：** URL/HTTP/字段错误抛 XiaomiError。
**算法及性能：** URL/HTTP/字段错误抛 XiaomiError。
**需求及验证证据：** 需求编号：R-02；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testBeaconKeyPathForBleCandidateWithoutListedToken::func testBeaconKeyPathForBleCandidateWithoutListedToken() async throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testExpiredQrThrows::func testExpiredQrThrows() async throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testLoginCancellationPropagatesFromLocationRequest::func testLoginCancellationPropagatesFromLocationRequest() async throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testLoginThenListDevices::func testLoginThenListDevices() async throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testSessionRoundTrip::func testSessionRoundTrip() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-parsettl-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseTTL(_:)#method#static func parseTTL(_ raw: String?) -> TimeInterval`
### XiaomiClient.parseTTL(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `static func parseTTL(_ raw: String?) -> TimeInterval`
**起止行：** 232–239
**访问级别：** internal（未显式声明）
**功能与设计目的：** 归一化 timeout 秒数。
**输入参数：** _ raw: String?
**返回值与错误：** 默认 300；正数解析；大于 1000 当毫秒；夹到 30…300。
**实现流程：** 默认 300；正数解析；大于 1000 当毫秒；夹到 30…300。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.requestQr()#method#public func requestQr() async throws -> QrTicket；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 静态同步辅助实现。
**边界条件：** 无效值回默认；O(1)。
**算法及性能：** 无效值回默认；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testParseTTL::func testParseTTL()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-downloadqrimage-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.downloadQrImage(_:)#method#public func downloadQrImage(_ ticket: QrTicket) async throws -> Data`
### XiaomiClient.downloadQrImage(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `public func downloadQrImage(_ ticket: QrTicket) async throws -> Data`
**起止行：** 243–252
**访问级别：** public
**功能与设计目的：** 下载二维码字节。
**输入参数：** _ ticket: QrTicket
**返回值与错误：** 校验 URL、GET、要求 200 和非空 body 后返回。
**实现流程：** 校验 URL、GET、要求 200 和非空 body 后返回。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.send(_:)#method#private func send(_ request: HTTPRequest) async throws -> HTTPResponse
**状态与副作用：** 网络、日志。
**并发及生命周期：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。
**边界条件：** 不解析图像格式；失败抛错误。
**算法及性能：** 不解析图像格式；失败抛错误。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testLoginThenListDevices::func testLoginThenListDevices() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-waitforscan-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.waitForScan(_:)#method#public func waitForScan(_ ticket: QrTicket) async throws -> LoginResult`
### XiaomiClient.waitForScan(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `public func waitForScan(_ ticket: QrTicket) async throws -> LoginResult`
**起止行：** 257–296
**访问级别：** public
**功能与设计目的：** 在 TTL 内轮询扫码。
**输入参数：** _ ticket: QrTicket
**返回值与错误：** 循环检查取消和 URL；网络错等 2 秒重试；非 200 过期；解析字段，凭据到达后 finishLogin；等待间隔 1 秒。
**实现流程：** 循环检查取消和 URL；网络错等 2 秒重试；非 200 过期；解析字段，凭据到达后 finishLogin；等待间隔 1 秒。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.finishLogin(_:)#method#private func finishLogin(_ fields: [String: String]) async throws -> LoginResult；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.hasValue(_:)#method#static func hasValue(_ value: String?) -> Bool；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFlatJson(_:)#method#static func parseFlatJson(_ text: String) -> [String: String]；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.send(_:)#method#private func send(_ request: HTTPRequest) async throws -> HTTPResponse；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.sleep(_:)#method#static func sleep(_ seconds: TimeInterval) async throws
**状态与副作用：** 网络、Cookie/登录状态、日志与挂起。
**并发及生命周期：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。
**边界条件：** 到期抛 qrExpired；取消传播；非 200 立即结束。
**算法及性能：** 到期抛 qrExpired；取消传播；非 200 立即结束。
**需求及验证证据：** 需求编号：R-02；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testBeaconKeyPathForBleCandidateWithoutListedToken::func testBeaconKeyPathForBleCandidateWithoutListedToken() async throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testExpiredQrThrows::func testExpiredQrThrows() async throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testLoginCancellationPropagatesFromLocationRequest::func testLoginCancellationPropagatesFromLocationRequest() async throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testLoginThenListDevices::func testLoginThenListDevices() async throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testSessionRoundTrip::func testSessionRoundTrip() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-finishlogin-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.finishLogin(_:)#method#private func finishLogin(_ fields: [String: String]) async throws -> LoginResult`
### XiaomiClient.finishLogin(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `private func finishLogin(_ fields: [String: String]) async throws -> LoginResult`
**起止行：** 298–334
**访问级别：** private
**功能与设计目的：** 校验扫码凭据并获取 serviceToken。
**输入参数：** _ fields: [String: String]
**返回值与错误：** 验证 userId/ssecurity；更新 actor 状态；跟随 location；检查取消；按 Cookie 字段回退取 token。
**实现流程：** 验证 userId/ssecurity；更新 actor 状态；跟随 location；检查取消；按 Cookie 字段回退取 token。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.waitForScan(_:)#method#public func waitForScan(_ ticket: QrTicket) async throws -> LoginResult；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.cookie(_:)#method#private func cookie(_ name: String) -> String?；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.followLocation(_:)#method#private func followLocation(_ start: String) async throws -> (status: Int, token: String)；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)
**状态与副作用：** 改变登录/location 状态并发请求。
**并发及生命周期：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。
**边界条件：** location 非取消错误记录后继续；缺 token 抛 login。
**算法及性能：** location 非取消错误记录后继续；缺 token 抛 login。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-followlocation-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.followLocation(_:)#method#private func followLocation(_ start: String) async throws -> (status: Int, token: String)`
### XiaomiClient.followLocation(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `private func followLocation(_ start: String) async throws -> (status: Int, token: String)`
**起止行：** 338–363
**访问级别：** private
**功能与设计目的：** 手工跟随至多十次重定向。
**输入参数：** _ start: String) async throws -> (status: Int, token: String
**返回值与错误：** 逐跳设请求头并发送；解析相对 location；终点取该响应 serviceToken。
**实现流程：** 逐跳设请求头并发送；解析相对 location；终点取该响应 serviceToken。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.finishLogin(_:)#method#private func finishLogin(_ fields: [String: String]) async throws -> LoginResult；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.cookie(_:)#method#private func cookie(_ name: String) -> String?；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.send(_:)#method#private func send(_ request: HTTPRequest) async throws -> HTTPResponse
**状态与副作用：** 网络和 Cookie 更新。
**并发及生命周期：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。
**边界条件：** 超过十跳返回 429/空 token；非法 URL 抛错。
**算法及性能：** 超过十跳返回 429/空 token；非法 URL 抛错。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue`
### XiaomiClient.callApi(region:path:dataJson:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue`
**起止行：** 368–419
**访问级别：** public
**功能与设计目的：** 加密 POST 云 API 并解密 JSON。
**输入参数：** region: String, path: String, dataJson: String
**返回值与错误：** 校验 ssecurity；生成 nonce/签名/参数；建 query/headers；请求 200；RC4 解密并解析 JSON。
**实现流程：** 校验 ssecurity；生成 nonce/签名/参数；建 query/headers；请求 200；RC4 解密并解析 JSON。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.collectDevices(region:homes:)#method#private func collectDevices(region: String, homes: JSONValue) async throws -> [RawDevice]；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.fetchBeaconKeyToken(region:did:)#method#public func fetchBeaconKeyToken(region: String, did: String) async throws -> String?；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.pickRegion()#method#private func pickRegion() async throws -> (region: String, homes: JSONValue)?；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.parseOrNil(_:)#method#public static func parseOrNil(_ text: String) -> JSONValue?；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:).closure@let-query-fields-map#closure#closure($0)#callsite#let query = fields.map；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.cookieHeader()#method#private func cookieHeader() -> String；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.escape(_:)#method#static func escape(_ value: String) -> String；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.send(_:)#method#private func send(_ request: HTTPRequest) async throws -> HTTPResponse；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.serverURL(_:)#method#public static func serverURL(_ region: String) -> String；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.decryptRC4(signedNonceB64:payloadB64:)#method#public static func decryptRC4(signedNonceB64: String, payloadB64: String) -> String?；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateEncParams(url:method:sn:nonce:params:ssecurity:)#method#public static func generateEncParams( url: String, method: String, sn: String, nonce: String, params: [(String, String)], ssecurity: String ) -> [(String, String)]?；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateNonce(millis:)#method#public static func generateNonce(millis: Int64) -> String；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.signedNonce(ssecurity:nonce:)#method#public static func signedNonce(ssecurity: String, nonce: String) -> String?
**状态与副作用：** 网络、Cookie、随机 nonce、日志。
**并发及生命周期：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。
**边界条件：** 凭据、编码、HTTP、解密和 JSON 错误均抛 XiaomiError。
**算法及性能：** 凭据、编码、HTTP、解密和 JSON 错误均抛 XiaomiError。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-closure-let-query-fields-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:).closure@let-query-fields-map#closure#closure($0)#callsite#let query = fields.map`
### XiaomiClient.callApi(region:path:dataJson:).closure@let-query-fields-map（closure）
**所属类型：** `XiaomiClient.callApi(region:path:dataJson:)`
**完整签名：** `closure($0)`
**起止行：** 385–385
**访问级别：** public
**功能与设计目的：** 将参数编码为查询字段。
**输入参数：** $0
**返回值与错误：** 逐 pair escape key/value 并拼接。
**实现流程：** 逐 pair escape key/value 并拼接。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 保留参数数组顺序；O(n)。
**算法及性能：** 保留参数数组顺序；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue`
**语法位置：** `let-query-fields-map`
**触发条件：** 父实现调用 map/filter/sort/contains/first(where:) 时。
**捕获值：** 当前元素、候选或比较数据；不捕获密钥本身。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 只计算过滤、排序或格式化结果。

<a id="sym-xiaomiclient-xiaomiclient-devices-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]`
### XiaomiClient.devices()（method）
**所属类型：** `XiaomiClient`
**完整签名：** `public func devices() async throws -> [MiDevice]`
**起止行：** 423–462
**访问级别：** public
**功能与设计目的：** 探测区域并生成设备清单。
**输入参数：** 无显式参数；读取 self 或 actor 状态
**返回值与错误：** 校验会话；必要时恢复 token；pickRegion/collectDevices；优先构造候选设备；取消检查；按品牌/token/名称排序。
**实现流程：** 校验会话；必要时恢复 token；pickRegion/collectDevices；优先构造候选设备；取消检查；按品牌/token/名称排序。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.buildDevice(_:region:)#method#private func buildDevice(_ raw: RawDevice, region: String) async -> MiDevice；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.collectDevices(region:homes:)#method#private func collectDevices(region: String, homes: JSONValue) async throws -> [RawDevice]；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.cookie(_:)#method#private func cookie(_ name: String) -> String?；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices().closure@let-priority-raws-filter#closure#closure($0)#callsite#let priority = raws.filter；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices().closure@let-rest-raws-filter#closure#closure($0)#callsite#let rest = raws.filter；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices().closure@return-result-sorted#closure#closure(a, b)#callsite#return result.sorted；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.followLocation(_:)#method#private func followLocation(_ start: String) async throws -> (status: Int, token: String)；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.hasValue(_:)#method#static func hasValue(_ value: String?) -> Bool；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.pickRegion()#method#private func pickRegion() async throws -> (region: String, homes: JSONValue)?
**状态与副作用：** 网络、server/Cookie、日志。
**并发及生命周期：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。
**边界条件：** 缺登录/location 或全部区域失败抛错；设备处理串行。
**算法及性能：** 缺登录/location 或全部区域失败抛错；设备处理串行。
**需求及验证证据：** 需求编号：R-02；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testBeaconKeyPathForBleCandidateWithoutListedToken::func testBeaconKeyPathForBleCandidateWithoutListedToken() async throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testLoginThenListDevices::func testLoginThenListDevices() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-devices-closure-let-priority-raws-filter-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices().closure@let-priority-raws-filter#closure#closure($0)#callsite#let priority = raws.filter`
### XiaomiClient.devices().closure@let-priority-raws-filter（closure）
**所属类型：** `XiaomiClient.devices()`
**完整签名：** `closure($0)`
**起止行：** 445–445
**访问级别：** public
**功能与设计目的：** 筛品牌/BLE 候选。
**输入参数：** $0
**返回值与错误：** 保留任一候选标志为真的 RawDevice。
**实现流程：** 保留任一候选标志为真的 RawDevice。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 保序；O(n)。
**算法及性能：** 保序；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]`
**语法位置：** `let-priority-raws-filter`
**触发条件：** 父实现调用 map/filter/sort/contains/first(where:) 时。
**捕获值：** 当前元素、候选或比较数据；不捕获密钥本身。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 只计算过滤、排序或格式化结果。

<a id="sym-xiaomiclient-xiaomiclient-devices-closure-let-rest-raws-filter-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices().closure@let-rest-raws-filter#closure#closure($0)#callsite#let rest = raws.filter`
### XiaomiClient.devices().closure@let-rest-raws-filter（closure）
**所属类型：** `XiaomiClient.devices()`
**完整签名：** `closure($0)`
**起止行：** 446–446
**访问级别：** public
**功能与设计目的：** 筛剩余设备。
**输入参数：** $0
**返回值与错误：** 保留两个候选标志均为 false 者。
**实现流程：** 保留两个候选标志均为 false 者。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 与优先组互斥；O(n)。
**算法及性能：** 与优先组互斥；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]`
**语法位置：** `let-rest-raws-filter`
**触发条件：** 父实现调用 map/filter/sort/contains/first(where:) 时。
**捕获值：** 当前元素、候选或比较数据；不捕获密钥本身。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 只计算过滤、排序或格式化结果。

<a id="sym-xiaomiclient-xiaomiclient-devices-closure-return-result-sorted-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices().closure@return-result-sorted#closure#closure(a, b)#callsite#return result.sorted`
### XiaomiClient.devices().closure@return-result-sorted（closure）
**所属类型：** `XiaomiClient.devices()`
**完整签名：** `closure(a, b)`
**起止行：** 457–461
**访问级别：** public
**功能与设计目的：** 比较设备排序优先级。
**输入参数：** a, b
**返回值与错误：** 品牌优先、token 优先、名称不区分大小写升序。
**实现流程：** 品牌优先、token 优先、名称不区分大小写升序。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 相等项无额外规则；O(n log n)。
**算法及性能：** 相等项无额外规则；O(n log n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]`
**语法位置：** `return-result-sorted`
**触发条件：** 父实现调用 map/filter/sort/contains/first(where:) 时。
**捕获值：** 当前元素、候选或比较数据；不捕获密钥本身。
**闭包输入输出：** a, b → Void (implicit)。
**闭包状态变化：** 只计算过滤、排序或格式化结果。

<a id="sym-xiaomiclient-xiaomiclient-pickregion-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.pickRegion()#method#private func pickRegion() async throws -> (region: String, homes: JSONValue)?`
### XiaomiClient.pickRegion()（method）
**所属类型：** `XiaomiClient`
**完整签名：** `private func pickRegion() async throws -> (region: String, homes: JSONValue)?`
**起止行：** 464–481
**访问级别：** private
**功能与设计目的：** 逐区探测 gethome。
**输入参数：** ) async throws -> (region: String, homes: JSONValue
**返回值与错误：** 按 regionOrder 请求；code=0 保存 server 并返回；普通失败记录后继续，取消传播。
**实现流程：** 按 regionOrder 请求；code=0 保存 server 并返回；普通失败记录后继续，取消传播。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCodeZero(_:)#method#static func isCodeZero(_ value: JSONValue) -> Bool；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)
**状态与副作用：** 网络、server、日志。
**并发及生命周期：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。
**边界条件：** 全部失败 nil；串行。
**算法及性能：** 全部失败 nil；串行。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-collectdevices-region-homes-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.collectDevices(region:homes:)#method#private func collectDevices(region: String, homes: JSONValue) async throws -> [RawDevice]`
### XiaomiClient.collectDevices(region:homes:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `private func collectDevices(region: String, homes: JSONValue) async throws -> [RawDevice]`
**起止行：** 490–528
**访问级别：** private
**功能与设计目的：** 逐家庭请求设备并去重。
**输入参数：** region: String, homes: JSONValue
**返回值与错误：** 读取 homelist；构造 owner/id payload；请求并跳过普通失败；提取设备并按非空 did 去重、标注候选。
**实现流程：** 读取 homelist；构造 owner/id payload；请求并跳过普通失败；提取设备并按非空 did 去重、标注候选。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.token(_:)#method#public static func token(_ raw: String?) -> String；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.extractDeviceList(_:)#method#static func extractDeviceList(_ response: JSONValue) -> [JSONValue]；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.hasValue(_:)#method#static func hasValue(_ value: String?) -> Bool；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCodeZero(_:)#method#static func isCodeZero(_ value: JSONValue) -> Bool；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCuktech(_:)#method#static func isCuktech(_ dev: JSONValue) -> Bool；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.looksBle(_:)#method#static func looksBle(_ dev: JSONValue) -> Bool
**状态与副作用：** 网络、临时集合、日志。
**并发及生命周期：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。
**边界条件：** 空 did 不去重；家庭请求串行。
**算法及性能：** 空 did 不去重；家庭请求串行。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-builddevice-region-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.buildDevice(_:region:)#method#private func buildDevice(_ raw: RawDevice, region: String) async -> MiDevice`
### XiaomiClient.buildDevice(_:region:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `private func buildDevice(_ raw: RawDevice, region: String) async -> MiDevice`
**起止行：** 530–564
**访问级别：** private
**功能与设计目的：** 从原始设备构造 MiDevice。
**输入参数：** _ raw: RawDevice, region: String
**返回值与错误：** 先取列表 token；仅候选设备再取 beacon key；校验 24 字符；读取在线状态并组装。
**实现流程：** 先取列表 token；仅候选设备再取 beacon key；校验 24 字符；读取在线状态并组装。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.fetchBeaconKeyToken(region:did:)#method#public func fetchBeaconKeyToken(region: String, did: String) async throws -> String?；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.keyToHex(_:)#method#public static func keyToHex(_ key: String?) -> String?
**状态与副作用：** 候选设备会请求网络；日志。
**并发及生命周期：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。
**边界条件：** 不抛错，token 获取异常被 try? 忽略。
**算法及性能：** 不抛错，token 获取异常被 try? 忽略。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-fetchbeaconkeytoken-region-did-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.fetchBeaconKeyToken(region:did:)#method#public func fetchBeaconKeyToken(region: String, did: String) async throws -> String?`
### XiaomiClient.fetchBeaconKeyToken(region:did:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `public func fetchBeaconKeyToken(region: String, did: String) async throws -> String?`
**起止行：** 568–583
**访问级别：** public
**功能与设计目的：** 从 beacon API 选 12 字节 token。
**输入参数：** region: String, did: String
**返回值与错误：** 调用云 API；检 code/result；解析字段候选并记录长度；返回最佳项。
**实现流程：** 调用云 API；检 code/result；解析字段候选并记录长度；返回最佳项。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.buildDevice(_:region:)#method#private func buildDevice(_ raw: RawDevice, region: String) async -> MiDevice；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.token(_:)#method#public static func token(_ raw: String?) -> String；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.fetchBeaconKeyToken(region:did:).closure@let-summary-parsed-candidates-map#closure#closure($0)#callsite#let summary = parsed.candidates.map；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCodeZero(_:)#method#static func isCodeZero(_ value: JSONValue) -> Bool；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFields(_:)#method#static func parseFields(_ inner: JSONValue) -> (candidates: [(String, String, Int)], best: String?)
**状态与副作用：** 网络和日志。
**并发及生命周期：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。
**边界条件：** 响应不合格 nil。
**算法及性能：** 响应不合格 nil。
**需求及验证证据：** 需求编号：R-02；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-fetchbeaconkeytoken-region-did-closure-let-summary-parsed-candidates-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.fetchBeaconKeyToken(region:did:).closure@let-summary-parsed-candidates-map#closure#closure($0)#callsite#let summary = parsed.candidates.map`
### XiaomiClient.fetchBeaconKeyToken(region:did:).closure@let-summary-parsed-candidates-map（closure）
**所属类型：** `XiaomiClient.fetchBeaconKeyToken(region:did:)`
**完整签名：** `closure($0)`
**起止行：** 580–580
**访问级别：** public
**功能与设计目的：** 生成候选字段长度日志。
**输入参数：** $0
**返回值与错误：** 每个 tuple 格式为名称:字节数B。
**实现流程：** 每个 tuple 格式为名称:字节数B。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.fetchBeaconKeyToken(region:did:)#method#public func fetchBeaconKeyToken(region: String, did: String) async throws -> String?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 临时字符串。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 不包含密钥文本；O(k)。
**算法及性能：** 不包含密钥文本；O(k)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.fetchBeaconKeyToken(region:did:)#method#public func fetchBeaconKeyToken(region: String, did: String) async throws -> String?`
**语法位置：** `let-summary-parsed-candidates-map`
**触发条件：** 父实现调用 map/filter/sort/contains/first(where:) 时。
**捕获值：** 当前元素、候选或比较数据；不捕获密钥本身。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 只计算过滤、排序或格式化结果。

<a id="sym-xiaomiclient-xiaomiclient-savesession-to-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.saveSession(to:)#method#public func saveSession(to url: URL) throws`
### XiaomiClient.saveSession(to:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `public func saveSession(to url: URL) throws`
**起止行：** 588–609
**访问级别：** public
**功能与设计目的：** 以 POSIX 权限保存会话。
**输入参数：** to url: URL
**返回值与错误：** 组 JSON；数字 userId 存数值；创建并设目录 0700；原子写；文件设 0600。
**实现流程：** 组 JSON；数字 userId 存数值；创建并设目录 0700；原子写；文件设 0600。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)
**状态与副作用：** 文件创建/权限/写入和日志。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 文件错误传播；会话内容明文。
**算法及性能：** 文件错误传播；会话内容明文。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testSessionRoundTrip::func testSessionRoundTrip() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-loadsession-from-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.loadSession(from:)#method#public func loadSession(from url: URL) throws`
### XiaomiClient.loadSession(from:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `public func loadSession(from url: URL) throws`
**起止行：** 611–625
**访问级别：** public
**功能与设计目的：** 读取 JSON 会话并恢复字段。
**输入参数：** from url: URL
**返回值与错误：** 读文件、解析对象；按别名取凭据；限定 region；location 清空并记日志。
**实现流程：** 读文件、解析对象；按别名取凭据；限定 region；location 清空并记日志。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.firstNonEmpty(_:_:)#method#static func firstNonEmpty(_ object: [String: Any], _ names: [String]) -> String?；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.log(_:)#method#private func log(_ text: String)
**状态与副作用：** 文件读取与 actor 状态更新。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** I/O/JSON 错误传播；非法 region 不写入。
**算法及性能：** I/O/JSON 错误传播；非法 region 不写入。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testSessionRoundTrip::func testSessionRoundTrip() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-firstnonempty-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.firstNonEmpty(_:_:)#method#static func firstNonEmpty(_ object: [String: Any], _ names: [String]) -> String?`
### XiaomiClient.firstNonEmpty(_:_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `static func firstNonEmpty(_ object: [String: Any], _ names: [String]) -> String?`
**起止行：** 627–635
**访问级别：** internal（未显式声明）
**功能与设计目的：** 按候选名取首个字符串或 NSNumber。
**输入参数：** _ object: [String: Any], _ names: [String]
**返回值与错误：** 顺序遍历；非空 String 原样返回，NSNumber 转 stringValue。
**实现流程：** 顺序遍历；非空 String 原样返回，NSNumber 转 stringValue。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.loadSession(from:)#method#public func loadSession(from url: URL) throws；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 静态同步辅助实现。
**边界条件：** 空字符串跳过；O(m)。
**算法及性能：** 空字符串跳过；O(m)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-parseflatjson-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFlatJson(_:)#method#static func parseFlatJson(_ text: String) -> [String: String]`
### XiaomiClient.parseFlatJson(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `static func parseFlatJson(_ text: String) -> [String: String]`
**起止行：** 642–653
**访问级别：** internal（未显式声明）
**功能与设计目的：** 解析米家扁平 JSON 包装。
**输入参数：** _ text: String
**返回值与错误：** 删 START/END、trim、parseOrNil、要求 object、逐值 flatString。
**实现流程：** 删 START/END、trim、parseOrNil、要求 object、逐值 flatString。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.requestQr()#method#public func requestQr() async throws -> QrTicket；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.waitForScan(_:)#method#public func waitForScan(_ ticket: QrTicket) async throws -> LoginResult；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/JSONValue.swift#JSONValue.parseOrNil(_:)#method#public static func parseOrNil(_ text: String) -> JSONValue?
**状态与副作用：** 临时字典。
**并发及生命周期：** 静态同步辅助实现。
**边界条件：** 空/非法/非对象返回空。
**算法及性能：** 空/非法/非对象返回空。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testParseFlatJsonStripsMarkers::func testParseFlatJsonStripsMarkers()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testParseFlatJsonToleratesGarbage::func testParseFlatJsonToleratesGarbage()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-hasvalue-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.hasValue(_:)#method#static func hasValue(_ value: String?) -> Bool`
### XiaomiClient.hasValue(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `static func hasValue(_ value: String?) -> Bool`
**起止行：** 655–658
**访问级别：** internal（未显式声明）
**功能与设计目的：** 按协议判断值是否有效。
**输入参数：** _ value: String?
**返回值与错误：** nil/空/精确 0/false 为 false。
**实现流程：** nil/空/精确 0/false 为 false。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.collectDevices(region:homes:)#method#private func collectDevices(region: String, homes: JSONValue) async throws -> [RawDevice]；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.devices()#method#public func devices() async throws -> [MiDevice]；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isLoggedIn#getter#public var isLoggedIn: Bool { get }；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.waitForScan(_:)#method#public func waitForScan(_ ticket: QrTicket) async throws -> LoginResult；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 静态同步辅助实现。
**边界条件：** 大小写敏感；O(n)。
**算法及性能：** 大小写敏感；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testHasValueAndIsCodeZero::func testHasValueAndIsCodeZero() throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-iscodezero-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCodeZero(_:)#method#static func isCodeZero(_ value: JSONValue) -> Bool`
### XiaomiClient.isCodeZero(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `static func isCodeZero(_ value: JSONValue) -> Bool`
**起止行：** 660–666
**访问级别：** internal（未显式声明）
**功能与设计目的：** 判定 JSON code 是否为整数零。
**输入参数：** _ value: JSONValue
**返回值与错误：** 仅 number/string 调 intValue 并比较 0。
**实现流程：** 仅 number/string 调 intValue 并比较 0。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.collectDevices(region:homes:)#method#private func collectDevices(region: String, homes: JSONValue) async throws -> [RawDevice]；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.fetchBeaconKeyToken(region:did:)#method#public func fetchBeaconKeyToken(region: String, did: String) async throws -> String?；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.pickRegion()#method#private func pickRegion() async throws -> (region: String, homes: JSONValue)?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 静态同步辅助实现。
**边界条件：** 缺失或类型不符 false。
**算法及性能：** 缺失或类型不符 false。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testHasValueAndIsCodeZero::func testHasValueAndIsCodeZero() throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-extractdevicelist-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.extractDeviceList(_:)#method#static func extractDeviceList(_ response: JSONValue) -> [JSONValue]`
### XiaomiClient.extractDeviceList(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `static func extractDeviceList(_ response: JSONValue) -> [JSONValue]`
**起止行：** 668–673
**访问级别：** internal（未显式声明）
**功能与设计目的：** 从响应取设备数组。
**输入参数：** _ response: JSONValue
**返回值与错误：** 先 device_info，再 list，否则空数组。
**实现流程：** 先 device_info，再 list，否则空数组。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.collectDevices(region:homes:)#method#private func collectDevices(region: String, homes: JSONValue) async throws -> [RawDevice]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 静态同步辅助实现。
**边界条件：** 值非数组时继续后备键。
**算法及性能：** 值非数组时继续后备键。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-iscuktech-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCuktech(_:)#method#static func isCuktech(_ dev: JSONValue) -> Bool`
### XiaomiClient.isCuktech(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `static func isCuktech(_ dev: JSONValue) -> Bool`
**起止行：** 675–685
**访问级别：** internal（未显式声明）
**功能与设计目的：** 按提示文本或 product ID 识别品牌。
**输入参数：** _ dev: JSONValue
**返回值与错误：** 拼 model/name/did/extra 小写文本并匹配 hints；检查三种 PID 字段是否 26126。
**实现流程：** 拼 model/name/did/extra 小写文本并匹配 hints；检查三种 PID 字段是否 26126。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.collectDevices(region:homes:)#method#private func collectDevices(region: String, homes: JSONValue) async throws -> [RawDevice]；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCuktech(_:).closure@if-cuktechhints-contains-where#closure#closure($0)#callsite#if cuktechHints.contains(where:；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCuktech(_:).closure@map#closure#closure($0)#callsite#.map
**状态与副作用：** 临时文本。
**并发及生命周期：** 静态同步辅助实现。
**边界条件：** 任一匹配即 true；字段缺失为空。
**算法及性能：** 任一匹配即 true；字段缺失为空。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testIsCuktechAndLooksBle::func testIsCuktechAndLooksBle() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testLoginThenListDevices::func testLoginThenListDevices() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-iscuktech-closure-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCuktech(_:).closure@map#closure#closure($0)#callsite#.map`
### XiaomiClient.isCuktech(_:).closure@map（closure）
**所属类型：** `XiaomiClient.isCuktech(_:)`
**完整签名：** `closure($0)`
**起止行：** 677–677
**访问级别：** internal（未显式声明）
**功能与设计目的：** 抽取品牌检测字段。
**输入参数：** $0
**返回值与错误：** 对 model/name/did/extra 取 flatString，缺失空串。
**实现流程：** 对 model/name/did/extra 取 flatString，缺失空串。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCuktech(_:)#method#static func isCuktech(_ dev: JSONValue) -> Bool；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 固定四键。
**算法及性能：** 固定四键。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCuktech(_:)#method#static func isCuktech(_ dev: JSONValue) -> Bool`
**语法位置：** `map`
**触发条件：** 父实现调用 map/filter/sort/contains/first(where:) 时。
**捕获值：** 当前元素、候选或比较数据；不捕获密钥本身。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 只计算过滤、排序或格式化结果。

<a id="sym-xiaomiclient-xiaomiclient-iscuktech-closure-if-cuktechhints-contains-where-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCuktech(_:).closure@if-cuktechhints-contains-where#closure#closure($0)#callsite#if cuktechHints.contains(where:`
### XiaomiClient.isCuktech(_:).closure@if-cuktechhints-contains-where（closure）
**所属类型：** `XiaomiClient.isCuktech(_:)`
**完整签名：** `closure($0)`
**起止行：** 680–680
**访问级别：** internal（未显式声明）
**功能与设计目的：** 查找品牌提示子串。
**输入参数：** $0
**返回值与错误：** 对 hint 调 hay.contains，首个命中停止。
**实现流程：** 对 hint 调 hay.contains，首个命中停止。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCuktech(_:)#method#static func isCuktech(_ dev: JSONValue) -> Bool；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 外层文本已小写。
**算法及性能：** 外层文本已小写。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.isCuktech(_:)#method#static func isCuktech(_ dev: JSONValue) -> Bool`
**语法位置：** `if-cuktechhints-contains-where`
**触发条件：** 父实现调用 map/filter/sort/contains/first(where:) 时。
**捕获值：** 当前元素、候选或比较数据；不捕获密钥本身。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 只计算过滤、排序或格式化结果。

<a id="sym-xiaomiclient-xiaomiclient-looksble-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.looksBle(_:)#method#static func looksBle(_ dev: JSONValue) -> Bool`
### XiaomiClient.looksBle(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `static func looksBle(_ dev: JSONValue) -> Bool`
**起止行：** 687–693
**访问级别：** internal（未显式声明）
**功能与设计目的：** 依据 model/name/extra 提示词判 BLE。
**输入参数：** _ dev: JSONValue
**返回值与错误：** 拼字段并小写；bleHints 查包含关系。
**实现流程：** 拼字段并小写；bleHints 查包含关系。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.collectDevices(region:homes:)#method#private func collectDevices(region: String, homes: JSONValue) async throws -> [RawDevice]；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.looksBle(_:).closure@map#closure#closure($0)#callsite#.map；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.looksBle(_:).closure@return-blehints-contains#closure#closure($0)#callsite#return bleHints.contains
**状态与副作用：** 临时文本。
**并发及生命周期：** 静态同步辅助实现。
**边界条件：** did 不参与；缺字段空串。
**算法及性能：** did 不参与；缺字段空串。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testIsCuktechAndLooksBle::func testIsCuktechAndLooksBle() throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-looksble-closure-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.looksBle(_:).closure@map#closure#closure($0)#callsite#.map`
### XiaomiClient.looksBle(_:).closure@map（closure）
**所属类型：** `XiaomiClient.looksBle(_:)`
**完整签名：** `closure($0)`
**起止行：** 689–689
**访问级别：** internal（未显式声明）
**功能与设计目的：** 抽取 BLE 检测字段。
**输入参数：** $0
**返回值与错误：** 对 model/name/extra 取 flatString，缺失空串。
**实现流程：** 对 model/name/extra 取 flatString，缺失空串。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.looksBle(_:)#method#static func looksBle(_ dev: JSONValue) -> Bool；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 固定三键。
**算法及性能：** 固定三键。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.looksBle(_:)#method#static func looksBle(_ dev: JSONValue) -> Bool`
**语法位置：** `map`
**触发条件：** 父实现调用 map/filter/sort/contains/first(where:) 时。
**捕获值：** 当前元素、候选或比较数据；不捕获密钥本身。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 只计算过滤、排序或格式化结果。

<a id="sym-xiaomiclient-xiaomiclient-looksble-closure-return-blehints-contains-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.looksBle(_:).closure@return-blehints-contains#closure#closure($0)#callsite#return bleHints.contains`
### XiaomiClient.looksBle(_:).closure@return-blehints-contains（closure）
**所属类型：** `XiaomiClient.looksBle(_:)`
**完整签名：** `closure($0)`
**起止行：** 692–692
**访问级别：** internal（未显式声明）
**功能与设计目的：** 判断 hay 是否含 BLE 提示。
**输入参数：** $0
**返回值与错误：** 对 hint 调 contains。
**实现流程：** 对 hint 调 contains。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.looksBle(_:)#method#static func looksBle(_ dev: JSONValue) -> Bool；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 首个命中停止。
**算法及性能：** 首个命中停止。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.looksBle(_:)#method#static func looksBle(_ dev: JSONValue) -> Bool`
**语法位置：** `return-blehints-contains`
**触发条件：** 父实现调用 map/filter/sort/contains/first(where:) 时。
**捕获值：** 当前元素、候选或比较数据；不捕获密钥本身。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 只计算过滤、排序或格式化结果。

<a id="sym-xiaomiclient-xiaomiclient-parsefields-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFields(_:)#method#static func parseFields(_ inner: JSONValue) -> (candidates: [(String, String, Int)], best: String?)`
### XiaomiClient.parseFields(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `static func parseFields(_ inner: JSONValue) -> (candidates: [(String, String, Int)], best: String?)`
**起止行：** 696–712
**访问级别：** internal（未显式声明）
**功能与设计目的：** 抽取 beacon 字段候选并择优。
**输入参数：** _ inner: JSONValue) -> (candidates: [(String, String, Int)], best: String?
**返回值与错误：** 仅 object 中的 String 经 keyToHex 成功后入列；按 key/token/ble_key/beaconkey 选择 12-byte，再取任意 12-byte，最后才退首候选。
**实现流程：** 仅 object 中的 String 经 keyToHex 成功后入列；按 key/token/ble_key/beaconkey 选择 12-byte，再取任意 12-byte，最后才退首候选。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.fetchBeaconKeyToken(region:did:)#method#public func fetchBeaconKeyToken(region: String, did: String) async throws -> String?；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFields(_:).closure@if-let-hit-candidates-first-where#closure#closure($0)#callsite#if let hit = candidates.first(where:；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFields(_:).closure@if-let-hit-candidates-first-where#closure#closure($0)#callsite#if let hit = candidates.first(where:#occurrence#2；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.keyToHex(_:)#method#public static func keyToHex(_ key: String?) -> String?
**状态与副作用：** 分配候选数组。
**并发及生命周期：** 静态同步辅助实现。
**边界条件：** 无优先名时字典次序不确定；空候选 nil。
**算法及性能：** 无优先名时字典次序不确定；空候选 nil。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testParseFieldsIgnoresNonStringValues::func testParseFieldsIgnoresNonStringValues() throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testParseFieldsPrefersKeyOfTwelveBytes::func testParseFieldsPrefersKeyOfTwelveBytes() throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-xiaomiclient-xiaomiclient-parsefields-closure-if-let-hit-candidates-first-where-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFields(_:).closure@if-let-hit-candidates-first-where#closure#closure($0)#callsite#if let hit = candidates.first(where:`
### XiaomiClient.parseFields(_:).closure@if-let-hit-candidates-first-where（closure）
**所属类型：** `XiaomiClient.parseFields(_:)`
**完整签名：** `closure($0)`
**起止行：** 704–704
**访问级别：** internal（未显式声明）
**功能与设计目的：** 查找指定字段名且 12 字节的候选。
**输入参数：** $0
**返回值与错误：** first(where:) 比名称和字节数。
**实现流程：** first(where:) 比名称和字节数。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFields(_:)#method#static func parseFields(_ inner: JSONValue) -> (candidates: [(String, String, Int)], best: String?)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 按数组首个匹配；O(k)。
**算法及性能：** 按数组首个匹配；O(k)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFields(_:)#method#static func parseFields(_ inner: JSONValue) -> (candidates: [(String, String, Int)], best: String?)`
**语法位置：** `if-let-hit-candidates-first-where`
**触发条件：** 父实现调用 map/filter/sort/contains/first(where:) 时。
**捕获值：** 当前元素、候选或比较数据；不捕获密钥本身。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 只计算过滤、排序或格式化结果。

<a id="sym-xiaomiclient-xiaomiclient-parsefields-closure-if-let-hit-candidates-first-where-closure-sig2"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFields(_:).closure@if-let-hit-candidates-first-where#closure#closure($0)#callsite#if let hit = candidates.first(where:#occurrence#2`
### XiaomiClient.parseFields(_:).closure@if-let-hit-candidates-first-where（closure）
**所属类型：** `XiaomiClient.parseFields(_:)`
**完整签名：** `closure($0)`
**起止行：** 708–708
**访问级别：** internal（未显式声明）
**功能与设计目的：** 查找指定字段名且 12 字节的候选。
**输入参数：** $0
**返回值与错误：** first(where:) 比名称和字节数。
**实现流程：** first(where:) 比名称和字节数。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFields(_:)#method#static func parseFields(_ inner: JSONValue) -> (candidates: [(String, String, Int)], best: String?)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 actor 隔离实现。
**边界条件：** 按数组首个匹配；O(k)。
**算法及性能：** 按数组首个匹配；O(k)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFields(_:)#method#static func parseFields(_ inner: JSONValue) -> (candidates: [(String, String, Int)], best: String?)`
**语法位置：** `if-let-hit-candidates-first-where`
**触发条件：** 父实现调用 map/filter/sort/contains/first(where:) 时。
**捕获值：** 当前元素、候选或比较数据；不捕获密钥本身。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 只计算过滤、排序或格式化结果。

<a id="sym-xiaomiclient-xiaomiclient-sleep-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.sleep(_:)#method#static func sleep(_ seconds: TimeInterval) async throws`
### XiaomiClient.sleep(_:)（method）
**所属类型：** `XiaomiClient`
**完整签名：** `static func sleep(_ seconds: TimeInterval) async throws`
**起止行：** 714–716
**访问级别：** internal（未显式声明）
**功能与设计目的：** 按秒挂起任务。
**输入参数：** _ seconds: TimeInterval
**返回值与错误：** 秒转纳秒并 await Task.sleep。
**实现流程：** 秒转纳秒并 await Task.sleep。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.waitForScan(_:)#method#public func waitForScan(_ ticket: QrTicket) async throws -> LoginResult；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 任务挂起。
**并发及生命周期：** 静态同步辅助实现。
**边界条件：** 取消错误传播；调用点传正值。
**算法及性能：** 取消错误传播；调用点传正值。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有可确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。
