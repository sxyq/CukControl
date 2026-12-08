<a id="sym-panelview-panelmodel-deletecapture-method-sig1"></a>
# `PanelModel.deleteCapture(_:)`

**签名：** `func deleteCapture(_ results: [CaptureResult])`<br>
**源码：** [PanelView.swift:114–157](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L114-L157)

**职责：** 异步删除选中归档记录文件及组级归档文件。
**状态 / 副作用：** 删除本机文件；更新 captures/archiveError。
**边界：** 记录级文件与组文件分别检查；异常后根据实际删除情况保留 UI 一致性。
**并发：** 删除在 capturesQueue；模型状态在主队列。

```mermaid
sequenceDiagram
    participant UI as PanelModel
    participant Q as capturesQueue
    participant FS as FileManager
    participant M as 主队列
    UI->>Q: async 删除记录
    Q->>FS: 删除记录 JSON / JSON.GZ 与归档文件
    alt 至少找到一个目标且删除完成
        Q->>M: 移除所选记录并清除错误
    else 未找到或删除失败
        Q->>FS: 根据 archiveExists 判定界面保留范围
        Q->>M: 更新可确认删除的记录与错误提示
    end
```

## 闭包
- [capturesqueue-async](deletecapture/closures/capturesqueue-async.md#sym-panelview-panelmodel-deletecapture-closure-capturesqueue-async-closure-sig1)

## 相关实现
- 被调者：[PanelModel.deleteCapture(_:).closure@capturesqueue-async](deletecapture/closures/capturesqueue-async.md#sym-panelview-panelmodel-deletecapture-closure-capturesqueue-async-closure-sig1)

**需求：** [R-11](../../../../../../10-需求/产品需求索引.md)
