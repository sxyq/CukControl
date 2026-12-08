<a id="sym-miblesession-miblesession-authenticate-method-sig1"></a>
# `MibleSession.authenticate()`

**签名：** `public func authenticate() async throws`<br>
**源码：** [MibleSession.swift:169–324](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L169-L324)

**职责：** 执行 Mible 初始化、密钥交换、登录与命令通道建立。
**状态 / 副作用：** GATT 订阅/写入/读队列、随机数、key/IV/counter 状态、trace 回调。
**边界：** 多个阶段超时抛 authentication；token 错误在 init 之前已拒；设备状态及通知顺序决定是否成功。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["清认证标志、建计时闭包"]
    N1["按序订阅四通道"]
    N2["A4 初始化并协商"]
    N3["处理重复 init 帧"]
    N4["回 F2 占位"]
    N5["订阅 authCtrl"]
    N6["执行 CMD_LOGIN/随机数/HKDF/HMAC 校验"]
    N7["可选挑战应答"]
    N8["读取认证结果"]
    N9["成功时 setupCommandChannel 并置 authenticated"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
    N7 --> N8
    N8 --> N9
```

## 相关实现
- 被调者：[MibleCrypto.hkdfSHA256(ikm:salt:info:outputByteCount:)](../../MibleCrypto/MibleCrypto/hkdfsha256-ikm-salt-info-outputbytecount.md#sym-miblecrypto-miblecrypto-hkdfsha256-ikm-salt-info-outputbytecount-method-sig1)
- 被调者：[MibleCrypto.hmacSHA256(key:message:)](../../MibleCrypto/MibleCrypto/hmacsha256-key-message.md#sym-miblecrypto-miblecrypto-hmacsha256-key-message-method-sig1)
- 被调者：[MibleSession.constantTimeEquals(_:_:)](constanttimeequals.md#sym-miblesession-miblesession-constanttimeequals-method-sig1)
- 被调者：[MibleSession.randomBytes(_:)](randombytes.md#sym-miblesession-miblesession-randombytes-method-sig1)
- 被调者：[MibleSession.read(_:_:)](read.md#sym-miblesession-miblesession-read-method-sig1)
- 被调者：[MibleSession.recvAuthResponse()](recvauthresponse.md#sym-miblesession-miblesession-recvauthresponse-method-sig1)
- 被调者：[MibleSession.setupCommandChannel()](setupcommandchannel.md#sym-miblesession-miblesession-setupcommandchannel-method-sig1)

```mermaid
flowchart LR
    N0["MibleCrypto.hkdfSHA256(ikm:salt:info:outputByteCount:)"]
    THIS --> N0
    N1["MibleCrypto.hmacSHA256(key:message:)"]
    THIS --> N1
    N2["MibleSession.constantTimeEquals(_:_:)"]
    THIS --> N2
    N3["MibleSession.randomBytes(_:)"]
    THIS --> N3
    N4["MibleSession.read(_:_:)"]
    THIS --> N4
    N5["MibleSession.recvAuthResponse()"]
    THIS --> N5
    N6["MibleSession.setupCommandChannel()"]
    THIS --> N6
    THIS["MibleSession.authenticate()"]
```

**需求：** [R-03](../../../../../../../10-需求/产品需求索引.md)
