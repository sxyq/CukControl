# `AutoSessionRecorder.swift`

源码：`src/macos/Sources/CuktechTray/Capture/AutoSessionRecorder.swift`

四口自动分段记录协调器。负责把蓝牙实时采样写入 `TelemetryStore`、按设备负载自动创建或封存历史分段（含空载倒计时、跨天切段与手动分段），以及重连时查询可续接会话并发起恢复询问。
