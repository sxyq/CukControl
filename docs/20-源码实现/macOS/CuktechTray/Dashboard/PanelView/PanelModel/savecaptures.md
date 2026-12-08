<a id="sym-panelview-panelmodel-savecaptures-method-sig1"></a>
# `PanelModel.saveCaptures(_:)`

**签名：** `func saveCaptures(_ records: [CaptureResult])`<br>
**源码：** [PanelView.swift:83–108](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L83-L108)

**职责：** 异步原子写 JSON、压缩为 gzip，并更新内存归档。
**状态 / 副作用：** 写 JSON、由 gzip 替换为压缩文件；更新 captures/archiveError。
**边界：** gzip 非零退出码转 CocoaError(.fileWriteUnknown)；写失败不报告成功。
**并发：** 文件操作在 capturesQueue；模型状态回主队列；waitUntilExit 阻塞该串行队列任务。

```mermaid
sequenceDiagram
    participant UI as PanelModel
    participant Q as capturesQueue
    participant FS as FileManager
    participant G as gzip
    participant M as 主队列
    UI->>Q: async 保存记录
    Q->>FS: 创建目录并设 0700
    Q->>FS: 原子写入 JSON
    Q->>G: gzip -f 并等待退出
    alt gzip 成功
        Q->>M: 替换同 ID 记录并清除错误
    else 写入或压缩失败
        Q->>M: 写入保存失败提示
    end
```

## 闭包
- [capturesqueue-async](savecaptures/closures/capturesqueue-async.md#sym-panelview-panelmodel-savecaptures-closure-capturesqueue-async-closure-sig1)

## 相关实现
- 被调者：[PanelModel.saveCaptures(_:).closure@capturesqueue-async](savecaptures/closures/capturesqueue-async.md#sym-panelview-panelmodel-savecaptures-closure-capturesqueue-async-closure-sig1)

**需求：** [R-11](../../../../../../10-需求/产品需求索引.md)
