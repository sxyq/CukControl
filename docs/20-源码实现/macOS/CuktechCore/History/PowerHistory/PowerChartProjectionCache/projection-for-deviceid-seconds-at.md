<a id="sym-powerhistory-powerchartprojectioncache-projection-for-deviceid-seconds-at-method-sig1"></a>
# `PowerChartProjectionCache.projection(for:deviceID:seconds:at:)`

**签名：** `public mutating func projection(for history: PowerHistory, deviceID: String?, seconds: Int, at now: Double = PowerHistory.now) -> PowerChartProjection`<br>
**源码：** [PowerHistory.swift:295–304](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L295-L304)

**职责：** 按设备、历史 revision、点数、末点时间、窗口长度和当前秒复用单项图表投影缓存。
**结果：** key 含设备、内容版本、历史数、末时间、窗口秒与 Int(now)；命中直接返回；否则 chartProjection 后保存。
**状态 / 副作用：** mutating 写 entry。
**边界：** 只缓存一个结果；now 同一整秒内变化不更新。

```mermaid
flowchart TD
    A[历史、设备、窗口与当前秒] --> B[构造缓存键]
    B --> C{已有条目且键相同}
    C -->|是| D[返回缓存 projection]
    C -->|否| E[重新计算 chartProjection]
    E --> F[替换单项缓存]
    F --> G[返回新 projection]
```
