<a id="sym-appsettings-deviceprofile-normalizedmac-method-sig1"></a>
# `DeviceProfile.normalizedMac(_:)`

**签名：** `static func normalizedMac(_ raw: String) -> String?`<br>
**源码：** [AppSettings.swift:18–22](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L18-L22)

**职责：** 校验 MAC 并输出大写、冒号分隔的规范格式。
**结果：** String?；不能解析为 6 字节时返回 nil；不抛错。
**状态 / 副作用：** 无写入；为格式化和拼接创建字符串/数组。
**边界：** 接受冒号、连字符或无分隔符；其它字符、非 12 位十六进制、长度不符返回 nil。

```mermaid
flowchart TD
    N0["去首尾空白"]
    N1["删除冒号和连字符"]
    N2["以 `bytes(_:count:)` 校验 6 字节"]
    N3["将各字节格式化为两位大写十六进制并以冒号连接"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [return-bytes-hex-count-6-map](normalizedmac/closures/return-bytes-hex-count-6-map.md#sym-appsettings-deviceprofile-normalizedmac-closure-return-bytes-hex-count-6-map-closure-sig1)

## 相关实现
- 调用者：[WizardModel.pick(_:)](../../../Pairing/WizardWindow/WizardModel/pick.md#sym-wizardwindow-wizardmodel-pick-method-sig1)
- 调用者：[WizardModel.submitManual()](../../../Pairing/WizardWindow/WizardModel/submitmanual.md#sym-wizardwindow-wizardmodel-submitmanual-method-sig1)
- 调用者：[AppSettings.init(from:)](../AppSettings/init-from.md#sym-appsettings-appsettings-init-from-initializer-sig1)
- 被调者：[DeviceProfile.bytes(_:count:)](bytes-count.md#sym-appsettings-deviceprofile-bytes-count-method-sig1)
- 被调者：[DeviceProfile.normalizedMac(_:).closure@return-bytes-hex-count-6-map](normalizedmac/closures/return-bytes-hex-count-6-map.md#sym-appsettings-deviceprofile-normalizedmac-closure-return-bytes-hex-count-6-map-closure-sig1)

```mermaid
flowchart LR
    N0["WizardModel.pick(_:)"]
    N0 --> THIS
    N1["WizardModel.submitManual()"]
    N1 --> THIS
    N2["AppSettings.init(from:)"]
    N2 --> THIS
    N3["DeviceProfile.bytes(_:count:)"]
    THIS --> N3
    THIS["DeviceProfile.normalizedMac(_:)"]
```
