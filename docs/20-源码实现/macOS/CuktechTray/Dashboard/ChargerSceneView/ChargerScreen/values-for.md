<a id="sym-chargersceneview-chargerscreen-values-for-method-sig1"></a>
# `ChargerScreen.values(for:)`

**签名：** `static func values(for snapshot: DeviceSnapshot) -> [String]`<br>
**源码：** [ChargerSceneView.swift:25–40](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L25-L40)

**职责：** 将快照整理成屏幕总功率、连接状态和四端口读数文本。
**结果：** 按固定索引布局的字符串数组；无错误。
**状态 / 副作用：** 仅新建数组。
**边界：** 未连接、端口关闭、合并乘客、无读数、空载分别显示不同状态。

```mermaid
flowchart TD
    N0["筛出启用且非合并乘客端口"]
    N1["完整读数时求和，否则显示缺值"]
    N2["逐端口写名称、功率、电压、电流、状态"]
    N0 --> N1
    N1 --> N2
```

## 闭包
[简单闭包锚点](values-for/closures.md)

## 相关实现
- 调用者：[ChargerMetalView.screenText](../ChargerMetalView/screentext.md#sym-chargersceneview-chargermetalview-screentext-getter-sig1)
- 调用者：[ChargerScreen.image(for:transparent:)](image-for-transparent.md#sym-chargersceneview-chargerscreen-image-for-transparent-method-sig1)
- 被调者：[WattStyle.format(_:)](../../../../CuktechCore/Protocol/MIoT/Models/WattStyle/format.md#sym-models-wattstyle-format-method-sig1)
- 被调者：[ChargerScreen.values(for:).closure@let-metered-snapshot-ports-filter](values-for/closures.md#sym-chargersceneview-chargerscreen-values-for-closure-let-metered-snapshot-ports-filter-closure-sig1)
- 被调者：[ChargerScreen.values(for:).closure@var-values-complete-wattstyle-format-metered-reduce-0](values-for/closures.md#sym-chargersceneview-chargerscreen-values-for-closure-var-values-complete-wattstyle-format-metered-reduce-0-closure-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.screenText"]
    N0 --> THIS
    N1["ChargerScreen.image(for:transparent:)"]
    N1 --> THIS
    N2["WattStyle.format(_:)"]
    THIS --> N2
    THIS["ChargerScreen.values(for:)"]
```
