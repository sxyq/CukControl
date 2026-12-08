<a id="sym-appsettings-appsettings-init-from-initializer-sig1"></a>
# `AppSettings.init(from:)`

**签名：** `public init(from decoder: Decoder) throws`<br>
**源码：** [AppSettings.swift:82–111](../../../../../../../src/macos/Sources/CuktechTray/Settings/AppSettings.swift#L82-L111)

**职责：** 兼容缺字段旧配置并校验本地范围、设备引用和时钟规则。
**结果：** 初始化 AppSettings；容器创建或字段类型不匹配的 DecodingError 通过 throws 传播；缺失字段使用默认值。
**状态 / 副作用：** 仅初始化字段；不写配置文件。
**边界：** 缺字段回落各自默认值；空/缺 devices 时才尝试 legacy MAC/token；无效设备或越界 port 的 clockRules 被过滤。

```mermaid
flowchart TD
    N0["取得 keyed container"]
    N1["逐项解码默认字段"]
    N2["pollInterval 限制在 0.5...10、chartSeconds 限制在 10...1800"]
    N3["优先读取非空 devices，否则将有效旧版顶层 MAC/token 转为一个 DeviceProfile"]
    N4["读取 selectedDevice"]
    N5["保留设备存在且端口为 nil 或 1...4 的 clockRules"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
[简单闭包锚点](init-from/closures.md)

## 相关实现
- 被调者：[AppSettings.init(from:).closure@filter](init-from/closures.md#sym-appsettings-appsettings-init-from-closure-filter-closure-sig1)
- 被调者：[DeviceProfile.normalizedMac(_:)](../DeviceProfile/normalizedmac.md#sym-appsettings-deviceprofile-normalizedmac-method-sig1)
