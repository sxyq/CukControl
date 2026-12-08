<a id="sym-micrypto-micrypto-signednonce-ssecurity-nonce-method-sig1"></a>
# `MiCrypto.signedNonce(ssecurity:nonce:)`

**签名：** `public static func signedNonce(ssecurity: String, nonce: String) -> String?`<br>
**源码：** [MiCrypto.swift:95–99](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L95-L99)

**职责：** 计算 base64(SHA256(decoded ssecurity + decoded nonce))。
**结果：** 分别 Base64 解码；任一失败 nil；拼接字节、计算 SHA256、Base64 编码摘要。
**状态 / 副作用：** 分配密钥拼接与摘要。
**边界：** 空解码字节可计算摘要；O(n)。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["分别 Base64 解码"]
    N1["任一失败 nil"]
    N2["拼接字节、计算 SHA256、Base64 编码摘要"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[XiaomiClient.callApi(region:path:dataJson:)](../../../../Account/XiaomiClient/XiaomiClient/callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)
- 被调者：[MiCrypto.b64Decode(_:)](b64decode.md#sym-micrypto-micrypto-b64decode-method-sig1)
- 被调者：[MiCrypto.b64Encode(_:)](b64encode.md#sym-micrypto-micrypto-b64encode-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.callApi(region:path:dataJson:)"]
    N0 --> THIS
    N1["MiCrypto.b64Decode(_:)"]
    THIS --> N1
    N2["MiCrypto.b64Encode(_:)"]
    THIS --> N2
    THIS["MiCrypto.signedNonce(ssecurity:nonce:)"]
```
