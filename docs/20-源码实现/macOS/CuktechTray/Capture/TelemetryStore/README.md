# `TelemetryStore.swift`

源码：`src/macos/Sources/CuktechTray/Capture/TelemetryStore.swift`

基于系统 `SQLite3` WAL 模式的本地遥测与归档存储层（位于 `~/Library/Application Support/CuktechTray/telemetry.sqlite`）。串行读写近期实时波形样本、自动/手动充电分段及分口统计，并包含历史 `.json.gz` 归档一次性迁移逻辑。
