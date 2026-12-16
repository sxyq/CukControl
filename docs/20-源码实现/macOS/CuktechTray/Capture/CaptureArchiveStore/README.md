# `CaptureArchiveStore.swift`

源码：`src/macos/Sources/CuktechTray/Capture/CaptureArchiveStore.swift`

## 归档读写

`CaptureArchiveStore` 在单个 utility 队列上串行读写本机采集目录。`loadSummaries` 只读取列表所需摘要；`loadGroup` 在用户选中归档后载入该组完整样本。读写完成结果回到主队列更新界面。

`save` 将同组 `CaptureResult` 编码为 JSON，再压缩为 JSON.GZ；`delete` 按归档组移除记录文件。`CaptureArchiveReader` 保留 JSON 与 JSON.GZ 读取兼容性。`flush` 等待队列中的持久化操作完成。

采集目录权限设为仅当前用户可读写。应用启动时不读取全部历史样本，归档列表打开后读取摘要，报告打开后读取详细样本。
