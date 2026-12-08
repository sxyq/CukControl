# HTTPTransport.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`
源码路径：`src/macos/Sources/CuktechCore/Account/HTTPTransport.swift`  
需求 R-02。XiaomiClient 通过 HTTPTransport 发送扫码登录及云请求；默认实现为 URLSessionTransport，测试 FakeTransport 仅实现协议。传输层无 Actor，网络由 URLSession 异步执行。

## 类型与属性

| 类型 | 全部属性 | 语义 |
| --- | --- | --- |
| `HTTPRequest` | `url:URL`,`method:String`,`headers:[String:String]`,`body:Data?`,`timeout:TimeInterval` | 请求字段与默认值 |
| `HTTPResponse` | `status:Int`,`headers:[String:String]`,`body:Data`,`cookies:[(name:String,value:String)]`,`location:String?` | 响应字段；Cookie 保留顺序 |
| `HTTPTransport` | `send(_:)` | Sendable 协议要求，无实现体 |
| `URLSessionTransport` | `session`,`redirectBlocker` | 私有 URLSession 与 delegate；@unchecked Sendable |
| `RedirectBlocker` | — | private NSObject / URLSessionTaskDelegate |

## 实现体

<a id="sym-httptransport-httprequest-init-url-method-headers-body-timeout-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#HTTPRequest.init(url:method:headers:body:timeout:)#initializer#public init(url: URL, method: String = "GET", headers: [String: String] = [:], body: Data? = nil, timeout: TimeInterval = 30)`
### HTTPRequest.init(url:method:headers:body:timeout:)（initializer）
**完整签名：** `public init(url: URL, method: String = "GET", headers: [String: String] = [:], body: Data? = nil, timeout: TimeInterval = 30)`
**所属类型：** `HTTPRequest`
**起止行：** 14–20
**访问级别：** public
**功能与设计目的：** 创建 HTTP 请求值。
**输入参数：** url、method、headers、body、timeout；后四项有源码默认值。；CSV 参数：url: URL, method: String = "GET", headers: [String: String] = [:], body: Data? = nil, timeout: TimeInterval = 30
**返回值与错误：** 返回赋值后的 HTTPRequest；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 依序将五个入参赋给同名属性。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只初始化值。
**并发及生命周期：** 同步 Sendable 值类型，无 Actor。
**边界条件：** 不检查 URL、超时或 header。
**算法及性能：** 固定五次赋值，O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-httptransport-httpresponse-init-status-headers-body-cookies-location-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#HTTPResponse.init(status:headers:body:cookies:location:)#initializer#public init(status: Int, headers: [String: String], body: Data, cookies: [(name: String, value: String)] = [], location: String? = nil)`
### HTTPResponse.init(status:headers:body:cookies:location:)（initializer）
**完整签名：** `public init(status: Int, headers: [String: String], body: Data, cookies: [(name: String, value: String)] = [], location: String? = nil)`
**所属类型：** `HTTPResponse`
**起止行：** 33–40
**访问级别：** public
**功能与设计目的：** 构造 HTTP 响应值，保留 Cookie 顺序与 Location。
**输入参数：** status、headers、body、cookies、location。；CSV 参数：status: Int, headers: [String: String], body: Data, cookies: [(name: String, value: String)] = [], location: String? = nil
**返回值与错误：** 返回 HTTPResponse；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 逐字段赋值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只初始化值。
**并发及生命周期：** 同步 Sendable 值类型，无 Actor。
**边界条件：** 不在此处归一化 headers。
**算法及性能：** O(1) 字段赋值。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-httptransport-httpresponse-cookie-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#HTTPResponse.cookie(_:)#method#public func cookie(_ name: String) -> String?`
### HTTPResponse.cookie(_:)（method）
**完整签名：** `public func cookie(_ name: String) -> String?`
**所属类型：** `HTTPResponse`
**起止行：** 42–44
**访问级别：** public
**功能与设计目的：** 按 Cookie 名取最后出现的值。
**输入参数：** name：精确 Cookie 名称。；CSV 参数：_ name: String
**返回值与错误：** 返回最后匹配的 value 或 nil；不抛错。；CSV 返回语义：String?
**实现流程：** 在 cookies 中 last(where:) 查找，再读 value。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#HTTPResponse.cookie(_:).closure@cookies-last#closure#closure($0)#callsite#cookies.last
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 重复名取末项；大小写敏感。
**算法及性能：** 最坏 O(n) 查找。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-httptransport-httpresponse-cookie-closure-cookies-last-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#HTTPResponse.cookie(_:).closure@cookies-last#closure#closure($0)#callsite#cookies.last`
### HTTPResponse.cookie(_:).closure@cookies-last（closure）
**完整签名：** `closure($0)`
**所属类型：** `HTTPResponse.cookie(_:)`
**起止行：** 43–43
**访问级别：** public
**功能与设计目的：** 筛选与入参名称相同的 Cookie。
**输入参数：** 一个 Cookie 元组与捕获的 name。；CSV 参数：$0
**返回值与错误：** 名称相等时 true，否则 false。；CSV 返回语义：Void (implicit)
**实现流程：** 比较 cookie.name 与 name。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#HTTPResponse.cookie(_:)#method#public func cookie(_ name: String) -> String?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无状态变化。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 精确字符串相等。
**算法及性能：** 每项 O(1)，查找最坏 O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#HTTPResponse.cookie(_:)#method#public func cookie(_ name: String) -> String?`
**语法位置：** cookies.last(where: name-match)
**触发条件：** 调用 cookie(name) 时对序列元素执行。
**捕获值：** name。
**闭包输入输出：** Cookie 元组 -> Bool。
**闭包状态变化：** 无。

<a id="sym-httptransport-httpresponse-header-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#HTTPResponse.header(_:)#method#public func header(_ name: String) -> String?`
### HTTPResponse.header(_:)（method）
**完整签名：** `public func header(_ name: String) -> String?`
**所属类型：** `HTTPResponse`
**起止行：** 46–48
**访问级别：** public
**功能与设计目的：** 按小写字段名读取响应头。
**输入参数：** name：响应头名。；CSV 参数：_ name: String
**返回值与错误：** 返回字典值或 nil；不抛错。；CSV 返回语义：String?
**实现流程：** lowercased 后以字典下标取值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 只按小写 key 查表。
**算法及性能：** 平均 O(1) 字典查询。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-httptransport-urlsessiontransport-init-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#URLSessionTransport.init()#initializer#public init()`
### URLSessionTransport.init()（initializer）
**完整签名：** `public init()`
**所属类型：** `URLSessionTransport`
**起止行：** 60–68
**访问级别：** public
**功能与设计目的：** 创建关闭自动 Cookie 与缓存、禁止重定向跟随的临时 URLSession。
**输入参数：** 无。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** URLSessionTransport；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 创建 ephemeral 配置；设置 Cookie/cache/request/resource 超时；建立 session 并设 delegate。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配网络会话和委托。
**并发及生命周期：** 非 Actor；类型声明 @unchecked Sendable；请求经 URLSession 异步执行。
**边界条件：** 请求 30 秒、资源 60 秒。
**算法及性能：** 固定配置，O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-httptransport-urlsessiontransport-deinit-deinitializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#URLSessionTransport.deinit#deinitializer#deinit`
### URLSessionTransport.deinit（deinitializer）
**完整签名：** `deinit`
**所属类型：** `URLSessionTransport`
**起止行：** 70–72
**访问级别：** 随所属类型可见（public）；析构器不可单独声明访问修饰符
**功能与设计目的：** 实例销毁时结束 URLSession 生命周期。
**输入参数：** 无。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 无返回与错误。；CSV 返回语义：Void (implicit)
**实现流程：** 调用 finishTasksAndInvalidate。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 停止接收新任务并让已有任务收尾。
**并发及生命周期：** 析构时同步调用；无 Actor。
**边界条件：** 只在对象释放时发生。
**算法及性能：** O(1) 委托调用。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-httptransport-urlsessiontransport-send-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#URLSessionTransport.send(_:)#method#public func send(_ request: HTTPRequest) async throws -> HTTPResponse`
### URLSessionTransport.send(_:)（method）
**完整签名：** `public func send(_ request: HTTPRequest) async throws -> HTTPResponse`
**所属类型：** `URLSessionTransport`
**起止行：** 74–107
**访问级别：** public
**功能与设计目的：** 发送 HTTPRequest 并将 Foundation 响应转为 HTTPResponse。
**输入参数：** request 的 URL、方法、头、正文、请求超时。；CSV 参数：_ request: HTTPRequest
**返回值与错误：** HTTPResponse；URLSession 网络错误原样抛出。；CSV 返回语义：HTTPResponse
**实现流程：** 构造 URLRequest 并复制字段；await data(for:)；非 HTTP 响应回 status 0；HTTP 头名小写化并合并同名值；取 Cookie、Location；构造响应。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#URLSessionTransport.send(_:).closure@map#closure#closure($0)#callsite#.map
**状态与副作用：** 网络 I/O，缓存响应字节。
**并发及生命周期：** async，无 Actor；URLSession 负责网络执行。
**边界条件：** 非 HTTPURLResponse 返回 0 状态及空头；不判业务状态码。
**算法及性能：** 头与 Cookie 转换 O(h+c)，正文空间 O(body)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-httptransport-urlsessiontransport-send-closure-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#URLSessionTransport.send(_:).closure@map#closure#closure($0)#callsite#.map`
### URLSessionTransport.send(_:).closure@map（closure）
**完整签名：** `closure($0)`
**所属类型：** `URLSessionTransport.send(_:)`
**起止行：** 98–98
**访问级别：** public
**功能与设计目的：** 把 Foundation Cookie 转为接口元组。
**输入参数：** HTTPCookie。；CSV 参数：$0
**返回值与错误：** name/value 元组。；CSV 返回语义：Void (implicit)
**实现流程：** 取两个字段并构造 tuple。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#URLSessionTransport.send(_:)#method#public func send(_ request: HTTPRequest) async throws -> HTTPResponse；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配结果数组，不改变 Cookie 存储。
**并发及生命周期：** 随 send 执行；闭包不逃逸。
**边界条件：** 不保留 Cookie 属性。
**算法及性能：** O(cookie 数)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#URLSessionTransport.send(_:)#method#public func send(_ request: HTTPRequest) async throws -> HTTPResponse`
**语法位置：** HTTPCookie.cookies(...).map
**触发条件：** 收到 HTTPURLResponse 并完成 Cookie 解析后。
**捕获值：** 无。
**闭包输入输出：** HTTPCookie -> (name,value)。
**闭包状态变化：** 无。

<a id="sym-httptransport-redirectblocker-urlsession-task-willperformhttpredirection-newrequest-completionhandler-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#RedirectBlocker.urlSession(_:task:willPerformHTTPRedirection:newRequest:completionHandler:)#method#func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void)`
### RedirectBlocker.urlSession(_:task:willPerformHTTPRedirection:newRequest:completionHandler:)（method）
**完整签名：** `func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void)`
**所属类型：** `RedirectBlocker`
**起止行：** 112–118
**访问级别：** private（成员未显式修饰；所属类型 RedirectBlocker 为 private）
**功能与设计目的：** 让调用方取得 3xx 响应，不让 URLSession 自动跳转。
**输入参数：** URLSession、task、response、newRequest、completionHandler 均由系统提供。；CSV 参数：_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void
**返回值与错误：** 无返回/抛错；通过 completionHandler(nil) 决定不跟随。；CSV 返回语义：Void)
**实现流程：** 直接调用完成回调并传 nil。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**框架动态调用：** URLSession 经 URLSessionTaskDelegate 在 HTTP 重定向时调用该方法。
**状态与副作用：** 改变重定向处理结果。
**并发及生命周期：** 由 URLSession delegate queue 调用；非 Actor。
**边界条件：** 仅处理框架的重定向事件。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。



