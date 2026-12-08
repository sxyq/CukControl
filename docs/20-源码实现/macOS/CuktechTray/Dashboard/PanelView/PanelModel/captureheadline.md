<a id="sym-panelview-panelmodel-captureheadline-getter-sig1"></a>
# `PanelModel.captureHeadline`

**签名：** `var captureHeadline: String? { get }`<br>
**源码：** [PanelView.swift:197–200](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L197-L200)

**职责：** 生成活动采集的持续时间与累计 Wh 摘要。
**结果：** String?；stats/start 任一缺失时 nil。
**边界：** 缺统计或开始时间时 nil。

```mermaid
flowchart TD
    N0["计算 Date().timeIntervalSince(start)"]
    N1["调用 CaptureResult.duration"]
    N2["格式化 energyWh"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 被调者：[CaptureResult.duration(_:)](../../../../CuktechCore/History/Capture/CaptureResult/duration.md#sym-capture-captureresult-duration-method-sig1)
