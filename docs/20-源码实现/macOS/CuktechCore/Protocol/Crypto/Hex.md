# Hex.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`
源码路径：`src/macos/Sources/CuktechCore/Protocol/Crypto/Hex.swift`  
需求 R-03 的字节密钥与向量辅助。纯内存同步函数，无 Actor 或 I/O；本仓库生产调用者未知。

## 类型与属性

| 扩展目标 | 全部属性/成员 | 语义 |
| --- | --- | --- |
| `Array where Element == UInt8` | `fromHex(_:)`、`hexString` | 静态 hex 解码与小写编码 getter |

## 实现体

<a id="sym-hex-array-where-element-uint8-fromhex-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/Hex.swift#Array where Element == UInt8.fromHex(_:)#method#public static func fromHex(_ string: String) -> [UInt8]`
### Array where Element == UInt8.fromHex(_:)（method）
**完整签名：** `public static func fromHex(_ string: String) -> [UInt8]`
**所属类型：** `Array where Element == UInt8`
**起止行：** 5–16
**访问级别：** public
**功能与设计目的：** 解码十六进制字节串。
**输入参数：** string：十六进制字符。；CSV 参数：_ string: String
**返回值与错误：** 返回成功解析的字节数组；无错误通道。；CSV 返回语义：[UInt8]
**实现流程：** 预留一半长度；从首字符以两字符步进；成功解析时追加字节；继续至尾。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配本地数组。
**并发及生命周期：** 同步纯计算。
**边界条件：** 无效片段跳过；奇数尾字符单独尝试；空串为空数组。
**算法及性能：** O(n) 字符处理；空间 O(输出)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::AesVectorTests::testFips197SingleBlocks::func testFips197SingleBlocks()`；`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::CcmVectorTests::testOpenRoundTrip::func testOpenRoundTrip() throws`；`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::CcmVectorTests::testRfc3610PacketVectorOneWithAAD::func testRfc3610PacketVectorOneWithAAD() throws`；`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::CcmVectorTests::testSealMatchesDotNet::func testSealMatchesDotNet() throws`；`src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift::CcmVectorTests::testTamperedTagIsRejected::func testTamperedTagIsRejected() throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-hex-array-where-element-uint8-hexstring-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/Hex.swift#Array where Element == UInt8.hexString#getter#public var hexString: String { get }`
### Array where Element == UInt8.hexString（getter）
**完整签名：** `public var hexString: String { get }`
**所属类型：** `Array where Element == UInt8`
**起止行：** 18–23
**访问级别：** public
**功能与设计目的：** 把字节数组格式化成小写双位 hex。
**输入参数：** 接收数组 self。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** String；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 按数组顺序格式化 `%02x` 并拼接。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配结果字符串。
**并发及生命周期：** 同步纯计算。
**边界条件：** 空数组为空串。
**算法及性能：** O(n) 时间与输出空间。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。



