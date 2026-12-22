# `CaptureArchiveStore.swift`

源码：`src/macos/Sources/CuktechTray/Capture/CaptureArchiveStore.swift`

## 归档读写

`CaptureArchiveStore` 在单个 utility 队列上串行读写本机采集目录。`loadSummaries` 调用 `CaptureArchiveReader.readSummaries(in:)` 读取列表摘要；`loadGroup` 调用 `readGroup(_:in:)` 在用户选中归档后载入该组完整样本。读写完成结果回到主队列更新界面。`CaptureArchiveReader.read(in:)` 保留完整目录读取能力，当前界面未调用。

`save` 将同组 `CaptureResult` 编码为 JSON，再压缩为 JSON.GZ；`delete` 按归档组移除记录文件。`CaptureArchiveReader` 保留 JSON 与 JSON.GZ 读取兼容性。`flush` 等待队列中的持久化操作完成。

采集目录权限设为仅当前用户可读写。应用启动时不读取全部历史样本，归档列表打开后读取摘要，报告打开后读取详细样本。
