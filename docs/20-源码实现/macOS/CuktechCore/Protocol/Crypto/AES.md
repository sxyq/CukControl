# AES.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`  
源码路径：`src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift`

## 类型与属性

AES 保存 rounds 与私有 roundKeys；静态 sbox 为 256-byte 查找表。实现 AES-128/192/256 加密方向，不提供解密。

## 实现体

<a id="sym-aes-aes-init-key-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.init(key:)#initializer#public init(key: [UInt8])`
### AES.init(key:)（initializer）
**所属类型：** `AES`
**完整签名：** `public init(key: [UInt8])`
**起止行：** 16–49
**访问级别：** public
**功能与设计目的：** 验证密钥长度并扩展 AES 轮密钥。
**输入参数：** key: [UInt8]
**返回值与错误：** 要求 16/24/32 byte；计算 Nk/Nr；装入初始 word；按 RotWord/SubWord/Rcon 与 AES-256 特例扩展；转为 round-key bytes。
**实现流程：** 要求 16/24/32 byte；计算 Nk/Nr；装入初始 word；按 RotWord/SubWord/Rcon 与 AES-256 特例扩展；转为 round-key bytes。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.mul2(_:)#method#@inline(__always) private static func mul2(_ x: UInt8) -> UInt8；src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.subWord(_:)#method#private static func subWord(_ word: UInt32) -> UInt32
**状态与副作用：** 保存 rounds 和 roundKeys。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 非法密钥以 precondition 终止；不抛 Swift 错误。
**算法及性能：** 非法密钥以 precondition 终止；不抛 Swift 错误。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-aes-aes-encryptblock-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.encryptBlock(_:)#method#public func encryptBlock(_ input: [UInt8]) -> [UInt8]`
### AES.encryptBlock(_:)（method）
**所属类型：** `AES`
**完整签名：** `public func encryptBlock(_ input: [UInt8]) -> [UInt8]`
**起止行：** 52–66
**访问级别：** public
**功能与设计目的：** 加密单个 16-byte AES 块。
**输入参数：** _ input: [UInt8]
**返回值与错误：** 要求 16 bytes；初始 AddRoundKey；中间轮执行 SubBytes/ShiftRows/MixColumns/AddRoundKey；末轮省略 MixColumns。
**实现流程：** 要求 16 bytes；初始 AddRoundKey；中间轮执行 SubBytes/ShiftRows/MixColumns/AddRoundKey；末轮省略 MixColumns。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.addRoundKey(_:_:)#method#private func addRoundKey(_ s: inout [UInt8], _ round: Int)；src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.mixColumns(_:)#method#private func mixColumns(_ s: inout [UInt8])；src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.shiftRows(_:)#method#private func shiftRows(_ s: inout [UInt8])；src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.subBytes(_:)#method#private func subBytes(_ s: inout [UInt8])
**状态与副作用：** 仅修改局部 state，返回新数组。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 输入长度不符触发 precondition；每次固定 16-byte block。
**算法及性能：** 输入长度不符触发 precondition；每次固定 16-byte block。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::AesVectorTests::testFips197SingleBlocks::func testFips197SingleBlocks()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-aes-aes-addroundkey-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.addRoundKey(_:_:)#method#private func addRoundKey(_ s: inout [UInt8], _ round: Int)`
### AES.addRoundKey(_:_:)（method）
**所属类型：** `AES`
**完整签名：** `private func addRoundKey(_ s: inout [UInt8], _ round: Int)`
**起止行：** 70–73
**访问级别：** private
**功能与设计目的：** 将指定轮密钥与 16-byte state XOR。
**输入参数：** _ s: inout [UInt8], _ round: Int
**返回值与错误：** round*16 定位 key slice；逐 byte XOR。
**实现流程：** round*16 定位 key slice；逐 byte XOR。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.encryptBlock(_:)#method#public func encryptBlock(_ input: [UInt8]) -> [UInt8]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 原地改 inout state。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** round 范围由 encryptBlock 生成；16 次操作。
**算法及性能：** round 范围由 encryptBlock 生成；16 次操作。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-aes-aes-subbytes-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.subBytes(_:)#method#private func subBytes(_ s: inout [UInt8])`
### AES.subBytes(_:)（method）
**所属类型：** `AES`
**完整签名：** `private func subBytes(_ s: inout [UInt8])`
**起止行：** 75–77
**访问级别：** private
**功能与设计目的：** 按 S-box 替换 state 每个字节。
**输入参数：** _ s: inout [UInt8]
**返回值与错误：** 对 16 个 byte 以其值索引静态 sbox。
**实现流程：** 对 16 个 byte 以其值索引静态 sbox。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.encryptBlock(_:)#method#public func encryptBlock(_ input: [UInt8]) -> [UInt8]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 原地改 state。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** state 固定 16 bytes；O(16)。
**算法及性能：** state 固定 16 bytes；O(16)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-aes-aes-shiftrows-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.shiftRows(_:)#method#private func shiftRows(_ s: inout [UInt8])`
### AES.shiftRows(_:)（method）
**所属类型：** `AES`
**完整签名：** `private func shiftRows(_ s: inout [UInt8])`
**起止行：** 80–88
**访问级别：** private
**功能与设计目的：** 按 AES state 列主序左移各行。
**输入参数：** _ s: inout [UInt8]
**返回值与错误：** 复制 state；对行 r/列 c 写入来源列 (c+r)%4；回写临时数组。
**实现流程：** 复制 state；对行 r/列 c 写入来源列 (c+r)%4；回写临时数组。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.encryptBlock(_:)#method#public func encryptBlock(_ input: [UInt8]) -> [UInt8]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 原地替换 state。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 固定 4×4 状态；O(16)。
**算法及性能：** 固定 4×4 状态；O(16)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-aes-aes-mixcolumns-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.mixColumns(_:)#method#private func mixColumns(_ s: inout [UInt8])`
### AES.mixColumns(_:)（method）
**所属类型：** `AES`
**完整签名：** `private func mixColumns(_ s: inout [UInt8])`
**起止行：** 90–99
**访问级别：** private
**功能与设计目的：** 对每列执行 GF(2^8) 线性变换。
**输入参数：** _ s: inout [UInt8]
**返回值与错误：** 读取列四 byte；按 AES 多项式组合 mul2/mul3 与 XOR 写回。
**实现流程：** 读取列四 byte；按 AES 多项式组合 mul2/mul3 与 XOR 写回。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.encryptBlock(_:)#method#public func encryptBlock(_ input: [UInt8]) -> [UInt8]；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.mul2(_:)#method#@inline(__always) private static func mul2(_ x: UInt8) -> UInt8；src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.mul3(_:)#method#@inline(__always) private static func mul3(_ x: UInt8) -> UInt8
**状态与副作用：** 原地改 state。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 固定四列；O(16)。
**算法及性能：** 固定四列；O(16)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-aes-aes-mul2-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.mul2(_:)#method#@inline(__always) private static func mul2(_ x: UInt8) -> UInt8`
### AES.mul2(_:)（method）
**所属类型：** `AES`
**完整签名：** `@inline(__always) private static func mul2(_ x: UInt8) -> UInt8`
**起止行：** 103–105
**访问级别：** private
**功能与设计目的：** 计算 GF(2^8) 乘 2。
**输入参数：** x: UInt8
**返回值与错误：** 高位为 1 时左移并异或 0x1b，否则左移。
**实现流程：** 高位为 1 时左移并异或 0x1b，否则左移。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.init(key:)#initializer#public init(key: [UInt8])；src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.mixColumns(_:)#method#private func mixColumns(_ s: inout [UInt8])；src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.mul3(_:)#method#@inline(__always) private static func mul3(_ x: UInt8) -> UInt8；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯值计算。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** UInt8 截断保持有限域结果；O(1)。
**算法及性能：** UInt8 截断保持有限域结果；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-aes-aes-mul3-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.mul3(_:)#method#@inline(__always) private static func mul3(_ x: UInt8) -> UInt8`
### AES.mul3(_:)（method）
**所属类型：** `AES`
**完整签名：** `@inline(__always) private static func mul3(_ x: UInt8) -> UInt8`
**起止行：** 107–109
**访问级别：** private
**功能与设计目的：** 计算 GF(2^8) 乘 3。
**输入参数：** x: UInt8
**返回值与错误：** 返回 mul2(x) XOR x。
**实现流程：** 返回 mul2(x) XOR x。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.mixColumns(_:)#method#private func mixColumns(_ s: inout [UInt8])；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.mul2(_:)#method#@inline(__always) private static func mul2(_ x: UInt8) -> UInt8
**状态与副作用：** 纯值计算。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 调用 mul2；O(1)。
**算法及性能：** 调用 mul2；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-aes-aes-subword-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.subWord(_:)#method#private static func subWord(_ word: UInt32) -> UInt32`
### AES.subWord(_:)（method）
**所属类型：** `AES`
**完整签名：** `private static func subWord(_ word: UInt32) -> UInt32`
**起止行：** 111–118
**访问级别：** private
**功能与设计目的：** 对 UInt32 的四个 byte 逐项 S-box 替换。
**输入参数：** _ word: UInt32
**返回值与错误：** 从高到低抽取 byte，查 sbox 并按原位移回拼。
**实现流程：** 从高到低抽取 byte，查 sbox 并按原位移回拼。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#AES.init(key:)#initializer#public init(key: [UInt8])；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 创建局部 UInt32。
**并发及生命周期：** 同步值计算，无 Actor；调用者负责并发隔离。
**边界条件：** 固定四字节；O(1)。
**算法及性能：** 固定四字节；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
