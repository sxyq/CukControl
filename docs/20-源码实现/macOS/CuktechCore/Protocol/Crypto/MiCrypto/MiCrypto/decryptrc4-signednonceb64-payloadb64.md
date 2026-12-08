<a id="sym-micrypto-micrypto-decryptrc4-signednonceb64-payloadb64-method-sig1"></a>
# `MiCrypto.decryptRC4(signedNonceB64:payloadB64:)`

**签名：** `public static func decryptRC4(signedNonceB64: String, payloadB64: String) -> String?`<br>
**源码：** [MiCrypto.swift:108–112](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L108-L112)

**职责：** Base64 解码后 RC4 解密并构造 UTF-8 字符串。
**结果：** 解码非空 key 和 payload；RC4-drop1024；String(decoding:as:)。
**状态 / 副作用：** 分配临时字节。
**边界：** 输入无效返回 nil；解码字节非有效 UTF-8 时以替换字符解码。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["解码非空 key 和 payload"]
    N1["RC4-drop1024"]
    N2["String(decoding:as:)"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[XiaomiClient.callApi(region:path:dataJson:)](../../../../Account/XiaomiClient/XiaomiClient/callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)
- 被调者：[MiCrypto.b64Decode(_:)](b64decode.md#sym-micrypto-micrypto-b64decode-method-sig1)
- 被调者：[MiCrypto.rc4Drop1024(key:data:)](rc4drop1024-key-data.md#sym-micrypto-micrypto-rc4drop1024-key-data-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.callApi(region:path:dataJson:)"]
    N0 --> THIS
    N1["MiCrypto.b64Decode(_:)"]
    THIS --> N1
    N2["MiCrypto.rc4Drop1024(key:data:)"]
    THIS --> N2
    THIS["MiCrypto.decryptRC4(signedNonceB64:payloadB64:)"]
```
