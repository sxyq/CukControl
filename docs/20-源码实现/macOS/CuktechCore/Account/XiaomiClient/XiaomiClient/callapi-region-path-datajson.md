<a id="sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1"></a>
# `XiaomiClient.callApi(region:path:dataJson:)`

**签名：** `public func callApi(region: String, path: String, dataJson: String) async throws -> JSONValue`<br>
**源码：** [XiaomiClient.swift:368–419](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L368-L419)

**职责：** 加密 POST 云 API 并解密 JSON。
**结果：** 校验 ssecurity；生成 nonce/签名/参数；建 query/headers；请求 200；RC4 解密并解析 JSON。
**状态 / 副作用：** 网络、Cookie、随机 nonce、日志。
**边界：** 凭据、编码、HTTP、解密和 JSON 错误均抛 XiaomiError。
**并发：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。

```mermaid
flowchart TD
    N0["校验 ssecurity"]
    N1["生成 nonce/签名/参数"]
    N2["建 query/headers"]
    N3["请求 200"]
    N4["RC4 解密并解析 JSON"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
[简单闭包锚点](callapi-region-path-datajson/closures.md)

## 相关实现
- 调用者：[XiaomiClient.collectDevices(region:homes:)](collectdevices-region-homes.md#sym-xiaomiclient-xiaomiclient-collectdevices-region-homes-method-sig1)
- 调用者：[XiaomiClient.fetchBeaconKeyToken(region:did:)](fetchbeaconkeytoken-region-did.md#sym-xiaomiclient-xiaomiclient-fetchbeaconkeytoken-region-did-method-sig1)
- 调用者：[XiaomiClient.pickRegion()](pickregion.md#sym-xiaomiclient-xiaomiclient-pickregion-method-sig1)
- 被调者：[JSONValue.parseOrNil(_:)](../../JSONValue/JSONValue/parseornil.md#sym-jsonvalue-jsonvalue-parseornil-method-sig1)
- 被调者：[XiaomiClient.callApi(region:path:dataJson:).closure@let-query-fields-map](callapi-region-path-datajson/closures.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-closure-let-query-fields-map-closure-sig1)
- 被调者：[XiaomiClient.cookieHeader()](cookieheader.md#sym-xiaomiclient-xiaomiclient-cookieheader-method-sig1)
- 被调者：[XiaomiClient.escape(_:)](escape.md#sym-xiaomiclient-xiaomiclient-escape-method-sig1)
- 被调者：[XiaomiClient.log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)
- 被调者：[XiaomiClient.send(_:)](send.md#sym-xiaomiclient-xiaomiclient-send-method-sig1)
- 被调者：[XiaomiClient.serverURL(_:)](serverurl.md#sym-xiaomiclient-xiaomiclient-serverurl-method-sig1)
- 被调者：[MiCrypto.decryptRC4(signedNonceB64:payloadB64:)](../../../Protocol/Crypto/MiCrypto/MiCrypto/decryptrc4-signednonceb64-payloadb64.md#sym-micrypto-micrypto-decryptrc4-signednonceb64-payloadb64-method-sig1)
- 被调者：[MiCrypto.generateEncParams(url:method:sn:nonce:params:ssecurity:)](../../../Protocol/Crypto/MiCrypto/MiCrypto/generateencparams-url-method-sn-nonce-params-ssecurity.md#sym-micrypto-micrypto-generateencparams-url-method-sn-nonce-params-ssecurity-method-sig1)
- 被调者：[MiCrypto.generateNonce(millis:)](../../../Protocol/Crypto/MiCrypto/MiCrypto/generatenonce-millis.md#sym-micrypto-micrypto-generatenonce-millis-method-sig1)
- 被调者：[MiCrypto.signedNonce(ssecurity:nonce:)](../../../Protocol/Crypto/MiCrypto/MiCrypto/signednonce-ssecurity-nonce.md#sym-micrypto-micrypto-signednonce-ssecurity-nonce-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.collectDevices(region:homes:)"]
    N0 --> THIS
    N1["XiaomiClient.fetchBeaconKeyToken(region:did:)"]
    N1 --> THIS
    N2["XiaomiClient.pickRegion()"]
    N2 --> THIS
    N3["JSONValue.parseOrNil(_:)"]
    THIS --> N3
    N4["XiaomiClient.cookieHeader()"]
    THIS --> N4
    N5["XiaomiClient.escape(_:)"]
    THIS --> N5
    N6["XiaomiClient.log(_:)"]
    THIS --> N6
    N7["XiaomiClient.send(_:)"]
    THIS --> N7
    N8["XiaomiClient.serverURL(_:)"]
    THIS --> N8
    N9["MiCrypto.decryptRC4(signedNonceB64:payloadB64:)"]
    THIS --> N9
    N10["MiCrypto.generateEncParams(url:method:sn:nonce:params:ssecurity:)"]
    THIS --> N10
    N11["MiCrypto.generateNonce(millis:)"]
    THIS --> N11
    N12["MiCrypto.signedNonce(ssecurity:nonce:)"]
    THIS --> N12
    THIS["XiaomiClient.callApi(region:path:dataJson:)"]
```
