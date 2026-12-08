# `AESCCM`

源码：[CCM.swift:9–169](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#L9-L169)

AES-CCM（NIST SP 800-38C），无 AAD 为主、AAD 也支持。  米家 BLE 的加密包用的是 CCM：nonce 12 字节（所以 L = 15 - 12 = 3）、tag 4 字节。 CryptoKit 未提供 CCM，因此这里实现该认证加密模式。 结果由 CuktechCoreTests 中的固定向量用例验证。 注意 B0 里编码了 tag 长度 t，t 参与第一块 MAC——少算这个就全错。

## 嵌套类型
- [InvalidParameter](InvalidParameter/README.md)
- [AuthenticationFailure](AuthenticationFailure/README.md)

## 实现入口
- [seal(key:nonce:plaintext:aad:tagLength:)](seal-key-nonce-plaintext-aad-taglength.md#sym-ccm-aesccm-seal-key-nonce-plaintext-aad-taglength-method-sig1)
- [open(key:nonce:ciphertext:tag:aad:)](open-key-nonce-ciphertext-tag-aad.md#sym-ccm-aesccm-open-key-nonce-ciphertext-tag-aad-method-sig1)
- [validate(keyLength:nonce:tagLength:messageLength:)](validate-keylength-nonce-taglength-messagelength.md#sym-ccm-aesccm-validate-keylength-nonce-taglength-messagelength-method-sig1)
- [b0(nonce:aadLength:messageLength:l:tagLength:)](b0-nonce-aadlength-messagelength-l-taglength.md#sym-ccm-aesccm-b0-nonce-aadlength-messagelength-l-taglength-method-sig1)
- [counterBlock(nonce:l:counter:)](counterblock-nonce-l-counter.md#sym-ccm-aesccm-counterblock-nonce-l-counter-method-sig1)
- [macTag(aes:nonce:aad:message:l:tagLength:)](mactag-aes-nonce-aad-message-l-taglength.md#sym-ccm-aesccm-mactag-aes-nonce-aad-message-l-taglength-method-sig1)
