# MiCrypto.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`  
源码路径：`src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift`

## 类型与属性

MiCrypto 保存 agentChars 与 deviceIdChars 两个静态字符表；其余为 Base64、RC4、SHA 签名、nonce 与 key 转换静态函数。

## 实现体

<a id="sym-micrypto-micrypto-rc4drop1024-key-data-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.rc4Drop1024(key:data:)#method#public static func rc4Drop1024(key: [UInt8], data: [UInt8]) -> [UInt8]`
### MiCrypto.rc4Drop1024(key:data:)（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func rc4Drop1024(key: [UInt8], data: [UInt8]) -> [UInt8]`
**起止行：** 17–42
**访问级别：** public
**功能与设计目的：** 执行 RC4 KSA/PRGA 并丢弃前 1024 keystream byte。
**输入参数：** key: [UInt8], data: [UInt8]
**返回值与错误：** 要求 key 非空；初始化 S；256 步 KSA；1024 步 PRGA 丢弃；再逐 data byte XOR keystream。
**实现流程：** 要求 key 非空；初始化 S；256 步 KSA；1024 步 PRGA 丢弃；再逐 data byte XOR keystream。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.decryptRC4(signedNonceB64:payloadB64:)#method#public static func decryptRC4(signedNonceB64: String, payloadB64: String) -> String?；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.encryptRC4(signedNonceB64:payload:)#method#public static func encryptRC4(signedNonceB64: String, payload: String) -> String?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只分配局部 S 和输出。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 空 key precondition 终止；对称加解密；O(1024+n)。
**算法及性能：** 空 key precondition 终止；对称加解密；O(1024+n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-b64encode-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.b64Encode(_:)#method#public static func b64Encode(_ raw: [UInt8]) -> String`
### MiCrypto.b64Encode(_:)（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func b64Encode(_ raw: [UInt8]) -> String`
**起止行：** 46–48
**访问级别：** public
**功能与设计目的：** 将 byte 数组编码为标准 Base64。
**输入参数：** _ raw: [UInt8]
**返回值与错误：** 构造 Data 后调用 base64EncodedString。
**实现流程：** 构造 Data 后调用 base64EncodedString。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.encryptRC4(signedNonceB64:payload:)#method#public static func encryptRC4(signedNonceB64: String, payload: String) -> String?；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateEncSignature(url:method:sn:params:)#method#public static func generateEncSignature(url: String, method: String, sn: String, params: [(String, String)]) -> String；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateNonce(millis:)#method#public static func generateNonce(millis: Int64) -> String；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.signedNonce(ssecurity:nonce:)#method#public static func signedNonce(ssecurity: String, nonce: String) -> String?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配 Data 和字符串。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 标准字母表/填充；O(n)。
**算法及性能：** 标准字母表/填充；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testKeyToHex::func testKeyToHex()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-b64decode-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.b64Decode(_:)#method#public static func b64Decode(_ text: String?) -> [UInt8]?`
### MiCrypto.b64Decode(_:)（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func b64Decode(_ text: String?) -> [UInt8]?`
**起止行：** 51–60
**访问级别：** public
**功能与设计目的：** 解码允许缺填充及 URL-safe 字母表的 Base64。
**输入参数：** _ text: String?
**返回值与错误：** nil 转空串、trim；空串返回空数组；补齐到 4 倍数；先标准解码再替换 -/_ 重试；失败 nil。
**实现流程：** nil 转空串、trim；空串返回空数组；补齐到 4 倍数；先标准解码再替换 -/_ 重试；失败 nil。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.decryptRC4(signedNonceB64:payloadB64:)#method#public static func decryptRC4(signedNonceB64: String, payloadB64: String) -> String?；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.encryptRC4(signedNonceB64:payload:)#method#public static func encryptRC4(signedNonceB64: String, payload: String) -> String?；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.keyToHex(_:)#method#public static func keyToHex(_ key: String?) -> String?；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.signedNonce(ssecurity:nonce:)#method#public static func signedNonce(ssecurity: String, nonce: String) -> String?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 创建临时字符串和 Data。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 不处理其他非 Base64 字符；空输入成功返回空字节。
**算法及性能：** 不处理其他非 Base64 字符；空输入成功返回空字节。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testNonceShape::func testNonceShape()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-randomstring-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.randomString(_:_:)#method#public static func randomString(_ alphabet: [Character], _ length: Int) -> String`
### MiCrypto.randomString(_:_:)（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func randomString(_ alphabet: [Character], _ length: Int) -> String`
**起止行：** 64–71
**访问级别：** public
**功能与设计目的：** 按 alphabet 随机选取指定数量字符。
**输入参数：** _ alphabet: [Character], _ length: Int
**返回值与错误：** 循环 length 次，每次以 Int.random 取合法索引并 append。
**实现流程：** 循环 length 次，每次以 Int.random 取合法索引并 append。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateAgent()#method#public static func generateAgent() -> String；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateDeviceId()#method#public static func generateDeviceId() -> String；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 随机数生成与字符串分配。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** alphabet 为空且 length>0 会产生无效随机范围；负 length 不迭代；O(length)。
**算法及性能：** alphabet 为空且 length>0 会产生无效随机范围；负 length 不迭代；O(length)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-generateagent-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateAgent()#method#public static func generateAgent() -> String`
### MiCrypto.generateAgent()（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func generateAgent() -> String`
**起止行：** 74–76
**访问级别：** public
**功能与设计目的：** 生成参考 Android/MIIO User-Agent。
**输入参数：** 无显式参数；读取所属值或静态状态
**返回值与错误：** 拼固定设备串及 11、6 位随机片段。
**实现流程：** 拼固定设备串及 11、6 位随机片段。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.randomString(_:_:)#method#public static func randomString(_ alphabet: [Character], _ length: Int) -> String
**状态与副作用：** 调用随机数生成。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 随机字符来自 agentChars；长度模板固定。
**算法及性能：** 随机字符来自 agentChars；长度模板固定。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-generatedeviceid-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateDeviceId()#method#public static func generateDeviceId() -> String`
### MiCrypto.generateDeviceId()（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func generateDeviceId() -> String`
**起止行：** 78–78
**访问级别：** public
**功能与设计目的：** 生成 16 位小写字母数字设备 ID。
**输入参数：** 无显式参数；读取所属值或静态状态
**返回值与错误：** 调用 randomString(deviceIdChars,16)。
**实现流程：** 调用 randomString(deviceIdChars,16)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.randomString(_:_:)#method#public static func randomString(_ alphabet: [Character], _ length: Int) -> String
**状态与副作用：** 随机数生成。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 输出长度固定 16。
**算法及性能：** 输出长度固定 16。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-generatenonce-millis-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateNonce(millis:)#method#public static func generateNonce(millis: Int64) -> String`
### MiCrypto.generateNonce(millis:)（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func generateNonce(millis: Int64) -> String`
**起止行：** 81–90
**访问级别：** public
**功能与设计目的：** 生成 12-byte nonce 并 Base64。
**输入参数：** millis: Int64
**返回值与错误：** 前 8 byte 随机；millis/60000 转 UInt32；后 4 byte 大端写分钟值；调用 b64Encode。
**实现流程：** 前 8 byte 随机；millis/60000 转 UInt32；后 4 byte 大端写分钟值；调用 b64Encode。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.b64Encode(_:)#method#public static func b64Encode(_ raw: [UInt8]) -> String
**状态与副作用：** 随机数生成。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 分钟数按 UInt32 截断；输入单位毫秒；固定 12 bytes。
**算法及性能：** 分钟数按 UInt32 截断；输入单位毫秒；固定 12 bytes。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testNonceShape::func testNonceShape()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-signednonce-ssecurity-nonce-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.signedNonce(ssecurity:nonce:)#method#public static func signedNonce(ssecurity: String, nonce: String) -> String?`
### MiCrypto.signedNonce(ssecurity:nonce:)（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func signedNonce(ssecurity: String, nonce: String) -> String?`
**起止行：** 95–99
**访问级别：** public
**功能与设计目的：** 计算 base64(SHA256(decoded ssecurity + decoded nonce))。
**输入参数：** ssecurity: String, nonce: String
**返回值与错误：** 分别 Base64 解码；任一失败 nil；拼接字节、计算 SHA256、Base64 编码摘要。
**实现流程：** 分别 Base64 解码；任一失败 nil；拼接字节、计算 SHA256、Base64 编码摘要。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.b64Decode(_:)#method#public static func b64Decode(_ text: String?) -> [UInt8]?；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.b64Encode(_:)#method#public static func b64Encode(_ raw: [UInt8]) -> String
**状态与副作用：** 分配密钥拼接与摘要。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 空解码字节可计算摘要；O(n)。
**算法及性能：** 空解码字节可计算摘要；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testEncParamsOrderAndDecrypt::func testEncParamsOrderAndDecrypt() throws`；`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testEncSignature::func testEncSignature()`；`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testRc4RoundTrip::func testRc4RoundTrip()`；`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testSignedNonce::func testSignedNonce()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testBeaconKeyPathForBleCandidateWithoutListedToken::func testBeaconKeyPathForBleCandidateWithoutListedToken() async throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testLoginThenListDevices::func testLoginThenListDevices() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-encryptrc4-signednonceb64-payload-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.encryptRC4(signedNonceB64:payload:)#method#public static func encryptRC4(signedNonceB64: String, payload: String) -> String?`
### MiCrypto.encryptRC4(signedNonceB64:payload:)（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func encryptRC4(signedNonceB64: String, payload: String) -> String?`
**起止行：** 102–105
**访问级别：** public
**功能与设计目的：** 用 signed nonce 密钥加密 UTF-8 payload 并 Base64。
**输入参数：** signedNonceB64: String, payload: String
**返回值与错误：** 解码 key；解码失败或空 key nil；RC4-drop1024(payload UTF-8)；Base64。
**实现流程：** 解码 key；解码失败或空 key nil；RC4-drop1024(payload UTF-8)；Base64。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateEncParams(url:method:sn:nonce:params:ssecurity:)#method#public static func generateEncParams( url: String, method: String, sn: String, nonce: String, params: [(String, String)], ssecurity: String ) -> [(String, String)]?；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.b64Decode(_:)#method#public static func b64Decode(_ text: String?) -> [UInt8]?；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.b64Encode(_:)#method#public static func b64Encode(_ raw: [UInt8]) -> String；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.rc4Drop1024(key:data:)#method#public static func rc4Drop1024(key: [UInt8], data: [UInt8]) -> [UInt8]
**状态与副作用：** 临时字节/字符串。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 空 key nil；O(1024+n)。
**算法及性能：** 空 key nil；O(1024+n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testRc4RoundTrip::func testRc4RoundTrip()`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testBeaconKeyPathForBleCandidateWithoutListedToken::func testBeaconKeyPathForBleCandidateWithoutListedToken() async throws`；`src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift::XiaomiClientTests::testLoginThenListDevices::func testLoginThenListDevices() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-decryptrc4-signednonceb64-payloadb64-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.decryptRC4(signedNonceB64:payloadB64:)#method#public static func decryptRC4(signedNonceB64: String, payloadB64: String) -> String?`
### MiCrypto.decryptRC4(signedNonceB64:payloadB64:)（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func decryptRC4(signedNonceB64: String, payloadB64: String) -> String?`
**起止行：** 108–112
**访问级别：** public
**功能与设计目的：** Base64 解码后 RC4 解密并构造 UTF-8 字符串。
**输入参数：** signedNonceB64: String, payloadB64: String
**返回值与错误：** 解码非空 key 和 payload；RC4-drop1024；String(decoding:as:)。
**实现流程：** 解码非空 key 和 payload；RC4-drop1024；String(decoding:as:)。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.b64Decode(_:)#method#public static func b64Decode(_ text: String?) -> [UInt8]?；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.rc4Drop1024(key:data:)#method#public static func rc4Drop1024(key: [UInt8], data: [UInt8]) -> [UInt8]
**状态与副作用：** 分配临时字节。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 输入无效返回 nil；解码字节非有效 UTF-8 时以替换字符解码。
**算法及性能：** 输入无效返回 nil；解码字节非有效 UTF-8 时以替换字符解码。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testEncParamsOrderAndDecrypt::func testEncParamsOrderAndDecrypt() throws`；`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testRc4RoundTrip::func testRc4RoundTrip()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-apipathpart-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.apiPathPart(_:)#method#public static func apiPathPart(_ url: String) -> String`
### MiCrypto.apiPathPart(_:)（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func apiPathPart(_ url: String) -> String`
**起止行：** 116–126
**访问级别：** public
**功能与设计目的：** 提取签名算法使用的 URL path 部分。
**输入参数：** _ url: String
**返回值与错误：** 取首个 com 之后片段；若再有 com 截在第二处；将 /app/ 替换为 /。
**实现流程：** 取首个 com 之后片段；若再有 com 截在第二处；将 /app/ 替换为 /。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateEncSignature(url:method:sn:params:)#method#public static func generateEncSignature(url: String, method: String, sn: String, params: [(String, String)]) -> String；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 创建 substring/string。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 找不到 com 原样返回；大小写敏感。
**算法及性能：** 找不到 com 原样返回；大小写敏感。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testApiPathPart::func testApiPathPart()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-generateencsignature-url-method-sn-params-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateEncSignature(url:method:sn:params:)#method#public static func generateEncSignature(url: String, method: String, sn: String, params: [(String, String)]) -> String`
### MiCrypto.generateEncSignature(url:method:sn:params:)（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func generateEncSignature(url: String, method: String, sn: String, params: [(String, String)]) -> String`
**起止行：** 129–136
**访问级别：** public
**功能与设计目的：** 按顺序生成 SHA1 请求签名。
**输入参数：** url: String, method: String, sn: String, params: [(String, String)]
**返回值与错误：** METHOD 大写、apiPathPart、每个有序 k=v、sn 用 & 拼接；SHA1 后 Base64。
**实现流程：** METHOD 大写、apiPathPart、每个有序 k=v、sn 用 & 拼接；SHA1 后 Base64。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateEncParams(url:method:sn:nonce:params:ssecurity:)#method#public static func generateEncParams( url: String, method: String, sn: String, nonce: String, params: [(String, String)], ssecurity: String ) -> [(String, String)]?；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.apiPathPart(_:)#method#public static func apiPathPart(_ url: String) -> String；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.b64Encode(_:)#method#public static func b64Encode(_ raw: [UInt8]) -> String
**状态与副作用：** 分配 parts/拼接串/摘要。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 参数顺序参与签名；O(n) 加 SHA1。
**算法及性能：** 参数顺序参与签名；O(n) 加 SHA1。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testEncSignature::func testEncSignature()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-generateencparams-url-method-sn-nonce-params-ssecurity-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateEncParams(url:method:sn:nonce:params:ssecurity:)#method#public static func generateEncParams( url: String, method: String, sn: String, nonce: String, params: [(String, String)], ssecurity: String ) -> [(String, String)]?`
### MiCrypto.generateEncParams(url:method:sn:nonce:params:ssecurity:)（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func generateEncParams( url: String, method: String, sn: String, nonce: String, params: [(String, String)], ssecurity: String ) -> [(String, String)]?`
**起止行：** 144–162
**访问级别：** public
**功能与设计目的：** 生成 RC4 加密 API 参数和签名字段。
**输入参数：**  url: String, method: String, sn: String, nonce: String, params: [(String, String)], ssecurity: String ) -> [(String, String
**返回值与错误：** 复制 params；先追加明文参数签名 rc4_hash__；逐字段值 RC4 加密；对加密字段再签名；追加不加密的 ssecurity/_nonce。
**实现流程：** 复制 params；先追加明文参数签名 rc4_hash__；逐字段值 RC4 加密；对加密字段再签名；追加不加密的 ssecurity/_nonce。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.callApi(region:path:dataJson:)#method#public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.encryptRC4(signedNonceB64:payload:)#method#public static func encryptRC4(signedNonceB64: String, payload: String) -> String?；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.generateEncSignature(url:method:sn:params:)#method#public static func generateEncSignature(url: String, method: String, sn: String, params: [(String, String)]) -> String
**状态与副作用：** 构造新字段数组及加密文本。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 任一加密失败 nil；返回顺序固定。
**算法及性能：** 任一加密失败 nil；返回顺序固定。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testEncParamsDoesNotReturnPlaintextOnEncryptionFailure::func testEncParamsDoesNotReturnPlaintextOnEncryptionFailure()`；`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testEncParamsOrderAndDecrypt::func testEncParamsOrderAndDecrypt() throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-keytohex-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.keyToHex(_:)#method#public static func keyToHex(_ key: String?) -> String?`
### MiCrypto.keyToHex(_:)（method）
**所属类型：** `MiCrypto`
**完整签名：** `public static func keyToHex(_ key: String?) -> String?`
**起止行：** 168–175
**访问级别：** public
**功能与设计目的：** 把 24 位 hex 或 Base64 key 规范成小写 hex。
**输入参数：** _ key: String?
**返回值与错误：** trim；若长度 24 且全为 hex 则 lowercased；否则 Base64 解码，要求非空并转 hex。
**实现流程：** trim；若长度 24 且全为 hex 则 lowercased；否则 Base64 解码，要求非空并转 hex。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.buildDevice(_:region:)#method#private func buildDevice(_ raw: RawDevice, region: String) async -> MiDevice；src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#XiaomiClient.parseFields(_:)#method#static func parseFields(_ inner: JSONValue) -> (candidates: [(String, String, Int)], best: String?)；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.b64Decode(_:)#method#public static func b64Decode(_ text: String?) -> [UInt8]?；src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.keyToHex(_:).closure@if-raw-count-24-raw-allsatisfy#closure#closure(c)#callsite#if raw.count == 24, raw.allSatisfy(
**状态与副作用：** 临时字符串/字节。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 空/无效/空解码 nil；24 字符只验证长度与 hex 字符。
**算法及性能：** 空/无效/空解码 nil；24 字符只验证长度与 hex 字符。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift::MiCryptoTests::testKeyToHex::func testKeyToHex()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-micrypto-micrypto-keytohex-closure-if-raw-count-24-raw-allsatisfy-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.keyToHex(_:).closure@if-raw-count-24-raw-allsatisfy#closure#closure(c)#callsite#if raw.count == 24, raw.allSatisfy(`
### MiCrypto.keyToHex(_:).closure@if-raw-count-24-raw-allsatisfy（closure）
**所属类型：** `MiCrypto.keyToHex(_:)`
**完整签名：** `closure(c)`
**起止行：** 170–170
**访问级别：** public
**功能与设计目的：** 判断每个字符是否为十六进制数字。
**输入参数：** c
**返回值与错误：** allSatisfy 将字符逐个交给 Character.isHexDigit。
**实现流程：** allSatisfy 将字符逐个交给 Character.isHexDigit。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.keyToHex(_:)#method#public static func keyToHex(_ key: String?) -> String?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 短路到首个非 hex；捕获 raw；O(n)。
**算法及性能：** 短路到首个非 hex；捕获 raw；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#MiCrypto.keyToHex(_:)#method#public static func keyToHex(_ key: String?) -> String?`
**语法位置：** `if-raw-count-24-raw-allsatisfy`
**触发条件：** 父实现体检查 24 位 hex 字符串时。
**捕获值：** raw（keyToHex 的 hex 字符分支）。
**闭包输入输出：** c → Bool。
**闭包状态变化：** 无。
