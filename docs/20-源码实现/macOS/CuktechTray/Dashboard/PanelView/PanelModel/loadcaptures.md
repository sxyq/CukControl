<a id="sym-panelview-panelmodel-loadcaptures-method-sig1"></a>
# `PanelModel.loadCaptures()`

**签名：** `func loadCaptures()`<br>
**源码：** [PanelView.swift:64–81](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L64-L81)

**职责：** 异步读取本机采集归档并发布条目或错误。
**状态 / 副作用：** 读取采集文件；更新 captures/archiveError。
**边界：** unreadable>0 时保留数据并显示数量；异常写入错误提示。
**并发：** 串行 utility queue 读盘；DispatchQueue.main.async 更新 ObservableObject。

```mermaid
sequenceDiagram
    participant UI as PanelModel
    participant Q as capturesQueue
    participant FS as FileManager
    participant AR as CaptureArchiveReader
    participant M as 主队列
    UI->>Q: async 读取
    Q->>FS: 创建 Captures 目录并设 0700
    Q->>AR: read(in: capturesDirectory)
    alt 读取完成
        AR-->>Q: records 与 unreadable
        Q->>M: 更新 captures 与 archiveError
    else 目录或读取失败
        Q->>M: 写入读取失败提示
    end
```

## 闭包
- [capturesqueue-async](loadcaptures/closures/capturesqueue-async.md#sym-panelview-panelmodel-loadcaptures-closure-capturesqueue-async-closure-sig1)

## 相关实现
- 被调者：[CaptureArchiveReader.read(in:)](../../../../CuktechCore/History/CaptureArchiveReader/CaptureArchiveReader/read-in.md#sym-capturearchivereader-capturearchivereader-read-in-method-sig1)
- 被调者：[PanelModel.loadCaptures().closure@capturesqueue-async](loadcaptures/closures/capturesqueue-async.md#sym-panelview-panelmodel-loadcaptures-closure-capturesqueue-async-closure-sig1)

**需求：** [R-11](../../../../../../10-需求/产品需求索引.md)
