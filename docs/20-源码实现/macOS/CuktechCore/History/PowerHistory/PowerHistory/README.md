# `PowerHistory`

源码：[PowerHistory.swift:96–607](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L96-L607)

保存单台设备四个端口的事件历史。每个端口独立使用单调采样时间；`PortHistorySample.wallTime` 保留真实日期时间。`measured` 可包含 0 W，`unchanged` 不产生新点，`missing`、`disconnected` 与 `sharedPassenger` 写入分段边界。累计 Wh/mAh 只积分相邻且间隔有效的实测点。

## 属性
- `eventLimit`：每端口最多 7,200 个事件。
- `retentionSeconds`：每端口最多保留 1,800 秒。
- `maximumSampleGap`：默认 5 秒，实测间隔按采样来源限定。
- `entries`、`firstEntry`：分端口保存事件及首个有效下标。
- `latestSample`、`latestEventTime`：逐端口最新有效采样和事件时间。
- `afterBoundary`：记录最近一次断点后的状态。
- `revision`
- `deviceID`
- `now`
- `count`
- `latestTime`
- `contentRevision`
- `storageCount`

`outputSummaryStatistics(in:)` 按窗口边界二分定位各端口事件，保留前边界样本，依最大有效采样间隔积分；缺测、断连和共用乘客事件切断积分。峰值按事件时刻重放有效读数并排除共享计量重复端口；平均值的分母为各端口有效带载区间并集。源码：[PowerHistory.swift:173–273](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L173-L273)。

## 主要入口

[init(deviceID:)](init-deviceid.md) 绑定设备；`record(_:)` 接受端口事件；[chartProjection(_:at:metrics:ports:)](chartprojection-at-metrics-ports.md) 生成逐端口 W/V/A/Wh/mAh 曲线与实测范围；`chartOutput(port:windowStart:maximumGap:)`、`statistics(port:in:maximumGap:)` 共享断点和积分口径；[portSamples(_:includingPrevious:)](portsamples-includingprevious.md) 只返回目标端口事件；`demo(c3Only:samples:now:)` 经正常事件入口构造演示历史。
