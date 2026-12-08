# CCM.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`  
源码路径：`src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift`

## 类型与属性

AESCCM 定义 InvalidParameter 与 AuthenticationFailure 错误；seal/open 采用 CCM，tag 默认 4 byte，nonce 长度决定 L。

## 实现体

<a id="sym-ccm-aesccm-seal-key-nonce-plaintext-aad-taglength-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.seal(key:nonce:plaintext:aad:tagLength:)#method#public static func seal( key: [UInt8], nonce: [UInt8], plaintext: [UInt8], aad: [UInt8] = [], tagLength: Int = 4 ) throws -> (ciphertext: [UInt8], tag: [UInt8])`
### AESCCM.seal(key:nonce:plaintext:aad:tagLength:)（method）
**所属类型：** `AESCCM`
**完整签名：** `public static func seal( key: [UInt8], nonce: [UInt8], plaintext: [UInt8], aad: [UInt8] = [], tagLength: Int = 4 ) throws -> (ciphertext: [UInt8], tag: [UInt8])`
**起止行：** 14–40
**访问级别：** public
**功能与设计目的：** 执行 CCM 加密并生成独立 tag。
**输入参数：**  key: [UInt8], nonce: [UInt8], plaintext: [UInt8], aad: [UInt8] = [], tagLength: Int = 4 ) throws -> (ciphertext: [UInt8], tag: [UInt8]
**返回值与错误：** validate 得 L；创建 AES；对明文/AAD 计算 MAC；用 counter 0 屏蔽 tag；counter 从 1 起生成 CTR keystream 并异或明文。
**实现流程：** validate 得 L；创建 AES；对明文/AAD 计算 MAC；用 counter 0 屏蔽 tag；counter 从 1 起生成 CTR keystream 并异或明文。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.encrypt(_:)#method#private func encrypt(_ plaintext: [UInt8]) throws -> [UInt8]；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.counterBlock(nonce:l:counter:)#method#private static func counterBlock(nonce: [UInt8], l: Int, counter: UInt64) -> [UInt8]；src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.macTag(aes:nonce:aad:message:l:tagLength:)#method#private static func macTag( aes: AES, nonce: [UInt8], aad: [UInt8], message: [UInt8], l: Int, tagLength: Int ) -> [UInt8]；src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.validate(keyLength:nonce:tagLength:messageLength:)#method#private static func validate(keyLength: Int, nonce: [UInt8], tagLength: Int, messageLength: Int) throws -> Int
**状态与副作用：** 分配 ciphertext/tag/块数组。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 不把 tag 拼进 ciphertext；校验错误抛 InvalidParameter；nonce/tag 约束由 validate。
**算法及性能：** 不把 tag 拼进 ciphertext；校验错误抛 InvalidParameter；nonce/tag 约束由 validate。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::CcmVectorTests::testRfc3610PacketVectorOneWithAAD::func testRfc3610PacketVectorOneWithAAD() throws`；`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::CcmVectorTests::testSealMatchesDotNet::func testSealMatchesDotNet() throws`；`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::CcmVectorTests::testUnsupportedAesKeyLengthIsRejected::func testUnsupportedAesKeyLengthIsRejected()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-ccm-aesccm-open-key-nonce-ciphertext-tag-aad-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.open(key:nonce:ciphertext:tag:aad:)#method#public static func open( key: [UInt8], nonce: [UInt8], ciphertext: [UInt8], tag: [UInt8], aad: [UInt8] = [] ) throws -> [UInt8]`
### AESCCM.open(key:nonce:ciphertext:tag:aad:)（method）
**所属类型：** `AESCCM`
**完整签名：** `public static func open( key: [UInt8], nonce: [UInt8], ciphertext: [UInt8], tag: [UInt8], aad: [UInt8] = [] ) throws -> [UInt8]`
**起止行：** 43–73
**访问级别：** public
**功能与设计目的：** 执行 CCM 解密并认证 tag。
**输入参数：**  key: [UInt8], nonce: [UInt8], ciphertext: [UInt8], tag: [UInt8], aad: [UInt8] = [] 
**返回值与错误：** validate；构造 AES；反屏蔽 tag；CTR 解密；重算 MAC；累积 XOR 差异，非零抛 AuthenticationFailure。
**实现流程：** validate；构造 AES；反屏蔽 tag；CTR 解密；重算 MAC；累积 XOR 差异，非零抛 AuthenticationFailure。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.decrypt(_:)#method#private func decrypt(_ data: [UInt8]) -> [UInt8]?；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.counterBlock(nonce:l:counter:)#method#private static func counterBlock(nonce: [UInt8], l: Int, counter: UInt64) -> [UInt8]；src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.macTag(aes:nonce:aad:message:l:tagLength:)#method#private static func macTag( aes: AES, nonce: [UInt8], aad: [UInt8], message: [UInt8], l: Int, tagLength: Int ) -> [UInt8]；src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.validate(keyLength:nonce:tagLength:messageLength:)#method#private static func validate(keyLength: Int, nonce: [UInt8], tagLength: Int, messageLength: Int) throws -> Int
**状态与副作用：** 分配明文及临时块。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 认证失败不返回明文；错误参数抛 InvalidParameter。
**算法及性能：** 认证失败不返回明文；错误参数抛 InvalidParameter。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::CcmVectorTests::testOpenRoundTrip::func testOpenRoundTrip() throws`；`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::CcmVectorTests::testRfc3610PacketVectorOneWithAAD::func testRfc3610PacketVectorOneWithAAD() throws`；`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::CcmVectorTests::testTamperedTagIsRejected::func testTamperedTagIsRejected() throws`；`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::CcmVectorTests::testUnsupportedAesKeyLengthIsRejected::func testUnsupportedAesKeyLengthIsRejected()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-ccm-aesccm-validate-keylength-nonce-taglength-messagelength-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.validate(keyLength:nonce:tagLength:messageLength:)#method#private static func validate(keyLength: Int, nonce: [UInt8], tagLength: Int, messageLength: Int) throws -> Int`
### AESCCM.validate(keyLength:nonce:tagLength:messageLength:)（method）
**所属类型：** `AESCCM`
**完整签名：** `private static func validate(keyLength: Int, nonce: [UInt8], tagLength: Int, messageLength: Int) throws -> Int`
**起止行：** 77–89
**访问级别：** private
**功能与设计目的：** 校验 CCM 密钥、nonce、tag 与消息长度并返回 L。
**输入参数：** keyLength: Int, nonce: [UInt8], tagLength: Int, messageLength: Int
**返回值与错误：** 接受 AES key 16/24/32；nonce 7…13；tag 4…16 且偶数；L=15−nonce.count 必须 2…8；检查 message length 可由 L byte 表示。
**实现流程：** 接受 AES key 16/24/32；nonce 7…13；tag 4…16 且偶数；L=15−nonce.count 必须 2…8；检查 message length 可由 L byte 表示。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.open(key:nonce:ciphertext:tag:aad:)#method#public static func open( key: [UInt8], nonce: [UInt8], ciphertext: [UInt8], tag: [UInt8], aad: [UInt8] = [] ) throws -> [UInt8]；src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.seal(key:nonce:plaintext:aad:tagLength:)#method#public static func seal( key: [UInt8], nonce: [UInt8], plaintext: [UInt8], aad: [UInt8] = [], tagLength: Int = 4 ) throws -> (ciphertext: [UInt8], tag: [UInt8])；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 任一条件失败抛 InvalidParameter。
**算法及性能：** 任一条件失败抛 InvalidParameter。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-ccm-aesccm-b0-nonce-aadlength-messagelength-l-taglength-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.b0(nonce:aadLength:messageLength:l:tagLength:)#method#private static func b0(nonce: [UInt8], aadLength: Int, messageLength: Int, l: Int, tagLength: Int) -> [UInt8]`
### AESCCM.b0(nonce:aadLength:messageLength:l:tagLength:)（method）
**所属类型：** `AESCCM`
**完整签名：** `private static func b0(nonce: [UInt8], aadLength: Int, messageLength: Int, l: Int, tagLength: Int) -> [UInt8]`
**起止行：** 92–108
**访问级别：** private
**功能与设计目的：** 编码 CCM 首个 CBC-MAC 块 B0。
**输入参数：** nonce: [UInt8], aadLength: Int, messageLength: Int, l: Int, tagLength: Int
**返回值与错误：** 拼 flags（AAD、tag 长度、L）、nonce 与 L-byte 大端消息长度。
**实现流程：** 拼 flags（AAD、tag 长度、L）、nonce 与 L-byte 大端消息长度。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.macTag(aes:nonce:aad:message:l:tagLength:)#method#private static func macTag( aes: AES, nonce: [UInt8], aad: [UInt8], message: [UInt8], l: Int, tagLength: Int ) -> [UInt8]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配 16-byte block。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 调用方保证 nonce 与 L 兼容；O(16)。
**算法及性能：** 调用方保证 nonce 与 L 兼容；O(16)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-ccm-aesccm-counterblock-nonce-l-counter-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.counterBlock(nonce:l:counter:)#method#private static func counterBlock(nonce: [UInt8], l: Int, counter: UInt64) -> [UInt8]`
### AESCCM.counterBlock(nonce:l:counter:)（method）
**所属类型：** `AESCCM`
**完整签名：** `private static func counterBlock(nonce: [UInt8], l: Int, counter: UInt64) -> [UInt8]`
**起止行：** 111–121
**访问级别：** private
**功能与设计目的：** 编码 CCM 计数器块 Ai。
**输入参数：** nonce: [UInt8], l: Int, counter: UInt64
**返回值与错误：** 首 byte 为 L−1；复制 nonce；将 counter 按 L byte 大端写尾部。
**实现流程：** 首 byte 为 L−1；复制 nonce；将 counter 按 L byte 大端写尾部。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.open(key:nonce:ciphertext:tag:aad:)#method#public static func open( key: [UInt8], nonce: [UInt8], ciphertext: [UInt8], tag: [UInt8], aad: [UInt8] = [] ) throws -> [UInt8]；src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.seal(key:nonce:plaintext:aad:tagLength:)#method#public static func seal( key: [UInt8], nonce: [UInt8], plaintext: [UInt8], aad: [UInt8] = [], tagLength: Int = 4 ) throws -> (ciphertext: [UInt8], tag: [UInt8])；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配 16-byte block。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 计数范围受 validate 的 L 限制；O(16)。
**算法及性能：** 计数范围受 validate 的 L 限制；O(16)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-ccm-aesccm-mactag-aes-nonce-aad-message-l-taglength-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.macTag(aes:nonce:aad:message:l:tagLength:)#method#private static func macTag( aes: AES, nonce: [UInt8], aad: [UInt8], message: [UInt8], l: Int, tagLength: Int ) -> [UInt8]`
### AESCCM.macTag(aes:nonce:aad:message:l:tagLength:)（method）
**所属类型：** `AESCCM`
**完整签名：** `private static func macTag( aes: AES, nonce: [UInt8], aad: [UInt8], message: [UInt8], l: Int, tagLength: Int ) -> [UInt8]`
**起止行：** 124–168
**访问级别：** private
**功能与设计目的：** 构造 AAD/明文 CBC-MAC 并返回 tag 前缀。
**输入参数：**  aes: AES, nonce: [UInt8], aad: [UInt8], message: [UInt8], l: Int, tagLength: Int 
**返回值与错误：** 编码 AAD 长度前缀；附 AAD 并补齐；追加 message；以 AES(B0) 初始化；逐 16-byte 块 XOR 后 AES 加密；截取 tagLength。
**实现流程：** 编码 AAD 长度前缀；附 AAD 并补齐；追加 message；以 AES(B0) 初始化；逐 16-byte 块 XOR 后 AES 加密；截取 tagLength。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.open(key:nonce:ciphertext:tag:aad:)#method#public static func open( key: [UInt8], nonce: [UInt8], ciphertext: [UInt8], tag: [UInt8], aad: [UInt8] = [] ) throws -> [UInt8]；src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.seal(key:nonce:plaintext:aad:tagLength:)#method#public static func seal( key: [UInt8], nonce: [UInt8], plaintext: [UInt8], aad: [UInt8] = [], tagLength: Int = 4 ) throws -> (ciphertext: [UInt8], tag: [UInt8])；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.b0(nonce:aadLength:messageLength:l:tagLength:)#method#private static func b0(nonce: [UInt8], aadLength: Int, messageLength: Int, l: Int, tagLength: Int) -> [UInt8]
**状态与副作用：** 分配缓冲与块数组。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 空 AAD 不编码长度；每个最后块零补齐；O(AAD+message) AES blocks。
**算法及性能：** 空 AAD 不编码长度；每个最后块零补齐；O(AAD+message) AES blocks。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
