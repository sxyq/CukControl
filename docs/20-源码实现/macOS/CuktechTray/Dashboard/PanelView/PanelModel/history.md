<a id="sym-panelview-panelmodel-history-getter-sig1"></a>
# `PanelModel.history`

**签名：** `private var history: PowerHistory { get }`<br>
**源码：** [PanelView.swift:189–189](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L189-L189)

**职责：** 选择当前图表数据源。
**结果：** PowerHistory；无显式错误。
**状态 / 副作用：** 可能构造临时空历史值；不改模型。
**边界：** 隔离演示历史优先于设备历史。

```mermaid
flowchart TD
    N0["优先 isolatedHistory"]
    N1["否则活动 device.history"]
    N2["都无时构造空 history"]
    N0 --> N1
    N1 --> N2
```
