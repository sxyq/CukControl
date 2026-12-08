<a id="sym-micrypto-micrypto-generateencparams-url-method-sn-nonce-params-ssecurity-method-sig1"></a>
# `MiCrypto.generateEncParams(url:method:sn:nonce:params:ssecurity:)`

**签名：** `public static func generateEncParams( url: String, method: String, sn: String, nonce: String, params: [(String, String)], ssecurity: String ) -> [(String, String)]?`<br>
**源码：** [MiCrypto.swift:144–162](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L144-L162)

**职责：** 生成 RC4 加密 API 参数和签名字段。
**结果：** 复制 params；先追加明文参数签名 rc4_hash__；逐字段值 RC4 加密；对加密字段再签名；追加不加密的 ssecurity/_nonce。
**状态 / 副作用：** 构造新字段数组及加密文本。
**边界：** 任一加密失败 nil；返回顺序固定。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["复制 params"]
    N1["先追加明文参数签名 rc4_hash__"]
    N2["逐字段值 RC4 加密"]
    N3["对加密字段再签名"]
    N4["追加不加密的 ssecurity/_nonce"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[XiaomiClient.callApi(region:path:dataJson:)](../../../../Account/XiaomiClient/XiaomiClient/callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)
- 被调者：[MiCrypto.encryptRC4(signedNonceB64:payload:)](encryptrc4-signednonceb64-payload.md#sym-micrypto-micrypto-encryptrc4-signednonceb64-payload-method-sig1)
- 被调者：[MiCrypto.generateEncSignature(url:method:sn:params:)](generateencsignature-url-method-sn-params.md#sym-micrypto-micrypto-generateencsignature-url-method-sn-params-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.callApi(region:path:dataJson:)"]
    N0 --> THIS
    N1["MiCrypto.encryptRC4(signedNonceB64:payload:)"]
    THIS --> N1
    N2["MiCrypto.generateEncSignature(url:method:sn:params:)"]
    THIS --> N2
    THIS["MiCrypto.generateEncParams(url:method:sn:nonce:params:ssecurity:)"]
```
