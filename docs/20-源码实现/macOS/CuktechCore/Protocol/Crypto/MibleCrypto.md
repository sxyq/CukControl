# MibleCrypto.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`
源码路径：`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleCrypto.swift`  
需求 R-03。MibleSession.authenticate 调用本页原语；按平台导入 CryptoKit 或 swift-crypto。同步密码学计算，无 Actor、文件或网络副作用。

## 类型与属性

| 类型 | 全部属性/成员 | 语义 |
| --- | --- | --- |
| `MibleCrypto` | `hmacSHA256`、`hkdfSHA256` | 静态 HMAC 与 HKDF 函数 |

## 实现体

<a id="sym-miblecrypto-miblecrypto-hmacsha256-key-message-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleCrypto.swift#MibleCrypto.hmacSHA256(key:message:)#method#public static func hmacSHA256(key: [UInt8], message: [UInt8]) -> [UInt8]`
### MibleCrypto.hmacSHA256(key:message:)（method）
**完整签名：** `public static func hmacSHA256(key: [UInt8], message: [UInt8]) -> [UInt8]`
**所属类型：** `MibleCrypto`
**起止行：** 11–14
**访问级别：** public
**功能与设计目的：** 计算 BLE 会话 HMAC-SHA256。
**输入参数：** key 与 message 原始字节。；CSV 参数：key: [UInt8], message: [UInt8]
**返回值与错误：** HMAC 认证码字节，不在本层抛错。；CSV 返回语义：[UInt8]
**实现流程：** 消息转 Data；密钥包装 SymmetricKey；调用 HMAC<SHA256>.authenticationCode；转字节数组。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate()#method#public func authenticate() async throws；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 密码学内存计算。
**并发及生命周期：** 同步，无 Actor。
**边界条件：** 本层不检查密钥长度。
**算法及性能：** HMAC-SHA256，32 字节输出，工作量随消息长度线性。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::MibleCryptoVectorTests::testHmacChecksMatchTheCSharpVersion::func testHmacChecksMatchTheCSharpVersion()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblecrypto-miblecrypto-hkdfsha256-ikm-salt-info-outputbytecount-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleCrypto.swift#MibleCrypto.hkdfSHA256(ikm:salt:info:outputByteCount:)#method#public static func hkdfSHA256( ikm: [UInt8], salt: [UInt8], info: String, outputByteCount: Int ) -> [UInt8]`
### MibleCrypto.hkdfSHA256(ikm:salt:info:outputByteCount:)（method）
**完整签名：** `public static func hkdfSHA256( ikm: [UInt8], salt: [UInt8], info: String, outputByteCount: Int ) -> [UInt8]`
**所属类型：** `MibleCrypto`
**起止行：** 17–30
**访问级别：** public
**功能与设计目的：** 派生 BLE 设备/应用 key 与 IV。
**输入参数：** ikm、salt 字节、UTF-8 info、outputByteCount。；CSV 参数： ikm: [UInt8], salt: [UInt8], info: String, outputByteCount: Int 
**返回值与错误：** 派生字节数组；本层无 throws。；CSV 返回语义：[UInt8]
**实现流程：** 构造 Data 与 SymmetricKey；调用 HKDF.deriveKey；从 key 原始缓冲复制字节。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate()#method#public func authenticate() async throws；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleCrypto.swift#MibleCrypto.hkdfSHA256(ikm:salt:info:outputByteCount:).closure@return-key-withunsafebytes#closure#closure($0)#callsite#return key.withUnsafeBytes
**状态与副作用：** 复制派生密钥。
**并发及生命周期：** 同步，无 Actor。
**边界条件：** 输出长度按参数；MibleSession 要求 64 字节。
**算法及性能：** HKDF-SHA256；空间随 outputByteCount 增长。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::MibleCryptoVectorTests::testHkdfDerivesTheSameKeysAsTheCSharpVersion::func testHkdfDerivesTheSameKeysAsTheCSharpVersion()`；`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::MibleCryptoVectorTests::testHmacChecksMatchTheCSharpVersion::func testHmacChecksMatchTheCSharpVersion()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblecrypto-miblecrypto-hkdfsha256-ikm-salt-info-outputbytecount-closure-return-key-withunsafebytes-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleCrypto.swift#MibleCrypto.hkdfSHA256(ikm:salt:info:outputByteCount:).closure@return-key-withunsafebytes#closure#closure($0)#callsite#return key.withUnsafeBytes`
### MibleCrypto.hkdfSHA256(ikm:salt:info:outputByteCount:).closure@return-key-withunsafebytes（closure）
**完整签名：** `closure($0)`
**所属类型：** `MibleCrypto.hkdfSHA256(ikm:salt:info:outputByteCount:)`
**起止行：** 29–29
**访问级别：** public
**功能与设计目的：** 复制派生 key 的原始缓冲。
**输入参数：** UnsafeRawBufferPointer。；CSV 参数：$0
**返回值与错误：** 同内容 [UInt8]。；CSV 返回语义：Void (implicit)
**实现流程：** 调用 Array($0)。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleCrypto.swift#MibleCrypto.hkdfSHA256(ikm:salt:info:outputByteCount:)#method#public static func hkdfSHA256( ikm: [UInt8], salt: [UInt8], info: String, outputByteCount: Int ) -> [UInt8]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配数组副本，不更改 key。
**并发及生命周期：** 同步、非逃逸借用。
**边界条件：** 缓冲仅在回调期间有效。
**算法及性能：** O(输出字节数) 时间与空间。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleCrypto.swift#MibleCrypto.hkdfSHA256(ikm:salt:info:outputByteCount:)#method#public static func hkdfSHA256( ikm: [UInt8], salt: [UInt8], info: String, outputByteCount: Int ) -> [UInt8]`
**语法位置：** derived key withUnsafeBytes
**触发条件：** HKDF 派生 key 完成后执行。
**捕获值：** 无。
**闭包输入输出：** 原始缓冲 -> [UInt8]。
**闭包状态变化：** 只构造拷贝。



