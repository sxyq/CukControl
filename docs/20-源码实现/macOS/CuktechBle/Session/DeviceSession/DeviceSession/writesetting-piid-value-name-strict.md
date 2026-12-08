<a id="sym-devicesession-devicesession-writesetting-piid-value-name-strict-method-sig1"></a>
# `DeviceSession.writeSetting(piid:value:name:strict:)`

**签名：** `private func writeSetting(piid: UInt16, value: UInt32, name: String, strict: Bool) async throws`<br>
**源码：** [DeviceSession.swift:562–585](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L562-L585)

**职责：** 通用设置先SET后GET，按strict选择是否比较值。
**状态 / 副作用：** 维护urgent计数并记录设置读写。
**边界：** strict=false仍要求有效GET，只不比较相等。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["urgent计数加并defer"]
    N1["锁内复核会话"]
    N2["SET timeout6"]
    N3["GET timeout4"]
    N4["成功码/UInt值有效后记日志"]
    N5["strict且不等抛错"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
- [try-await-withtransactionlock-urgent-true](writesetting-piid-value-name-strict/closures/try-await-withtransactionlock-urgent-true.md#sym-devicesession-devicesession-writesetting-piid-value-name-strict-closure-try-await-withtransactionlock-urgent-true-closure-sig1)

## 相关实现
- 调用者：[DeviceSession.setCountdown(port:minutes:)](setcountdown-port-minutes.md#sym-devicesession-devicesession-setcountdown-port-minutes-method-sig1)
- 调用者：[DeviceSession.setIdleScreenOff(_:)](setidlescreenoff.md#sym-devicesession-devicesession-setidlescreenoff-method-sig1)
- 调用者：[DeviceSession.setLanguage(_:)](setlanguage.md#sym-devicesession-devicesession-setlanguage-method-sig1)
- 调用者：[DeviceSession.setScreenLock(_:)](setscreenlock.md#sym-devicesession-devicesession-setscreenlock-method-sig1)
- 调用者：[DeviceSession.setScreenTimeout(_:)](setscreentimeout.md#sym-devicesession-devicesession-setscreentimeout-method-sig1)
- 调用者：[DeviceSession.setUSBLowCurrent(_:)](setusblowcurrent.md#sym-devicesession-devicesession-setusblowcurrent-method-sig1)
- 被调者：[DeviceSession.log(_:)](log.md#sym-devicesession-devicesession-log-method-sig1)
- 被调者：[DeviceSession.withTransactionLock](withtransactionlock.md#sym-devicesession-devicesession-withtransactionlock-method-sig1)
- 被调者：[DeviceSession.writeSetting(piid:value:name:strict:).closure@try-await-withtransactionlock-urgent-true](writesetting-piid-value-name-strict/closures/try-await-withtransactionlock-urgent-true.md#sym-devicesession-devicesession-writesetting-piid-value-name-strict-closure-try-await-withtransactionlock-urgent-true-closure-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.setCountdown(port:minutes:)"]
    N0 --> THIS
    N1["DeviceSession.setIdleScreenOff(_:)"]
    N1 --> THIS
    N2["DeviceSession.setLanguage(_:)"]
    N2 --> THIS
    N3["DeviceSession.setScreenLock(_:)"]
    N3 --> THIS
    N4["DeviceSession.setScreenTimeout(_:)"]
    N4 --> THIS
    N5["DeviceSession.setUSBLowCurrent(_:)"]
    N5 --> THIS
    N6["DeviceSession.log(_:)"]
    THIS --> N6
    N7["DeviceSession.withTransactionLock"]
    THIS --> N7
    THIS["DeviceSession.writeSetting(piid:value:name:strict:)"]
```
