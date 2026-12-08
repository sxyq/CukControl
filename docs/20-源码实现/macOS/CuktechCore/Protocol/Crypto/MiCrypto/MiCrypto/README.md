# `MiCrypto`

源码：[MiCrypto.swift:9–176](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L9-L176)

小米云 API 登录所需的加密原语。

## 属性
- `agentChars`
- `deviceIdChars`

## 实现入口
- [rc4Drop1024(key:data:)](rc4drop1024-key-data.md#sym-micrypto-micrypto-rc4drop1024-key-data-method-sig1)
- [b64Encode(_:)](b64encode.md#sym-micrypto-micrypto-b64encode-method-sig1)
- [b64Decode(_:)](b64decode.md#sym-micrypto-micrypto-b64decode-method-sig1)
- [randomString(_:_:)](randomstring.md#sym-micrypto-micrypto-randomstring-method-sig1)
- [generateAgent()](generateagent.md#sym-micrypto-micrypto-generateagent-method-sig1)
- [generateDeviceId()](generatedeviceid.md#sym-micrypto-micrypto-generatedeviceid-method-sig1)
- [generateNonce(millis:)](generatenonce-millis.md#sym-micrypto-micrypto-generatenonce-millis-method-sig1)
- [signedNonce(ssecurity:nonce:)](signednonce-ssecurity-nonce.md#sym-micrypto-micrypto-signednonce-ssecurity-nonce-method-sig1)
- [encryptRC4(signedNonceB64:payload:)](encryptrc4-signednonceb64-payload.md#sym-micrypto-micrypto-encryptrc4-signednonceb64-payload-method-sig1)
- [decryptRC4(signedNonceB64:payloadB64:)](decryptrc4-signednonceb64-payloadb64.md#sym-micrypto-micrypto-decryptrc4-signednonceb64-payloadb64-method-sig1)
- [apiPathPart(_:)](apipathpart.md#sym-micrypto-micrypto-apipathpart-method-sig1)
- [generateEncSignature(url:method:sn:params:)](generateencsignature-url-method-sn-params.md#sym-micrypto-micrypto-generateencsignature-url-method-sn-params-method-sig1)
- [generateEncParams(url:method:sn:nonce:params:ssecurity:)](generateencparams-url-method-sn-nonce-params-ssecurity.md#sym-micrypto-micrypto-generateencparams-url-method-sn-nonce-params-ssecurity-method-sig1)
- [keyToHex(_:)](keytohex.md#sym-micrypto-micrypto-keytohex-method-sig1)
