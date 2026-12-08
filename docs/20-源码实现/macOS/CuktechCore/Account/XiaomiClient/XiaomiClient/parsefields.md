<a id="sym-xiaomiclient-xiaomiclient-parsefields-method-sig1"></a>
# `XiaomiClient.parseFields(_:)`

**签名：** `static func parseFields(_ inner: JSONValue) -> (candidates: [(String, String, Int)], best: String?)`<br>
**源码：** [XiaomiClient.swift:696–712](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L696-L712)

**职责：** 抽取 beacon 字段候选并择优。
**结果：** 仅 object 中的 String 经 keyToHex 成功后入列；按 key/token/ble_key/beaconkey 选择 12-byte，再取任意 12-byte，最后才退首候选。
**状态 / 副作用：** 分配候选数组。
**边界：** 无优先名时字典次序不确定；空候选 nil。

## 闭包
- [if-let-hit-candidates-first-where](parsefields/closures/if-let-hit-candidates-first-where-1.md#sym-xiaomiclient-xiaomiclient-parsefields-closure-if-let-hit-candidates-first-where-closure-sig1)
- [if-let-hit-candidates-first-where](parsefields/closures/if-let-hit-candidates-first-where-2.md#sym-xiaomiclient-xiaomiclient-parsefields-closure-if-let-hit-candidates-first-where-closure-sig2)

## 相关实现
- 调用者：[XiaomiClient.fetchBeaconKeyToken(region:did:)](fetchbeaconkeytoken-region-did.md#sym-xiaomiclient-xiaomiclient-fetchbeaconkeytoken-region-did-method-sig1)
- 被调者：[XiaomiClient.parseFields(_:).closure@if-let-hit-candidates-first-where](parsefields/closures/if-let-hit-candidates-first-where-1.md#sym-xiaomiclient-xiaomiclient-parsefields-closure-if-let-hit-candidates-first-where-closure-sig1)
- 被调者：[XiaomiClient.parseFields(_:).closure@if-let-hit-candidates-first-where](parsefields/closures/if-let-hit-candidates-first-where-2.md#sym-xiaomiclient-xiaomiclient-parsefields-closure-if-let-hit-candidates-first-where-closure-sig2)
- 被调者：[MiCrypto.keyToHex(_:)](../../../Protocol/Crypto/MiCrypto/MiCrypto/keytohex.md#sym-micrypto-micrypto-keytohex-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.fetchBeaconKeyToken(region:did:)"]
    N0 --> THIS
    N1["MiCrypto.keyToHex(_:)"]
    THIS --> N1
    THIS["XiaomiClient.parseFields(_:)"]
```
