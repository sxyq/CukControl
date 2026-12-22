<a id="sym-panelview-panelmodel-history-getter-sig1"></a>
# `PanelModel.history`

**签名：** `private var history: PowerHistory { get }`<br>
**源码：** [PanelView.swift:182–182](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L182-L182)

**职责：** 选择当前图表数据源。
**结果：** PowerHistory；无显式错误。
**状态 / 副作用：** 可能构造临时空历史值；不改模型。
**边界：** 使用当前设备历史；未选择设备时创建空历史值。

```mermaid
flowchart TD
    N0["存在设备时读取 device.history"]
    N1["无设备时创建空 PowerHistory"]
    N0 --> N1
```
