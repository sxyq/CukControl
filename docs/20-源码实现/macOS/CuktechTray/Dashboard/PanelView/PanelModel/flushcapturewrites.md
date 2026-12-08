<a id="sym-panelview-panelmodel-flushcapturewrites-method-sig1"></a>
# `PanelModel.flushCaptureWrites()`

**签名：** `func flushCaptureWrites()`<br>
**源码：** [PanelView.swift:110–112](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L110-L112)

**职责：** 等待此前串行归档写任务完成。

**流程：** 在 capturesQueue 上执行 sync 空块，作为队列屏障。
**状态 / 副作用：** 同步等待队列中先前任务结束。
**边界：** 不刷新队列之后提交的任务。
**并发：** 调用线程阻塞至队列到达屏障。

## 闭包
[简单闭包锚点](flushcapturewrites/closures.md)

## 相关实现
- 被调者：[PanelModel.flushCaptureWrites().closure@capturesqueue-sync](flushcapturewrites/closures.md#sym-panelview-panelmodel-flushcapturewrites-closure-capturesqueue-sync-closure-sig1)
