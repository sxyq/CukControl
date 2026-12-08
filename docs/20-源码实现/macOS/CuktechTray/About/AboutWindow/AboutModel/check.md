<a id="sym-aboutwindow-aboutmodel-check-method-sig1"></a>
# `AboutModel.check()`

**签名：** `func check()`<br>
**源码：** [AboutWindow.swift:146–165](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L146-L165)

**职责：** 仅在用户触发时查询发布。
**状态 / 副作用：** 更新 model.state，产生网络访问。
**边界：** 重复点击在 checking 状态忽略。
**并发：** Task 不存为属性，窗口关闭不取消查询；状态发布在主线程。

```mermaid
flowchart TD
    N0["checking 时返回"]
    N1["设 checking"]
    N2["Task await latestMacRelease"]
    N3["MainActor.run 比较 BuildInfo.version，写 newer/upToDate/failed"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [task](check/closures/task.md#sym-aboutwindow-aboutmodel-check-closure-task-closure-sig1)

## 相关实现
- 被调者：[AboutModel.check().closure@task](check/closures/task.md#sym-aboutwindow-aboutmodel-check-closure-task-closure-sig1)
- 被调者：[UpdateChecker.isNewer(_:than:)](../UpdateChecker/isnewer-than.md#sym-aboutwindow-updatechecker-isnewer-than-method-sig1)
- 被调者：[UpdateChecker.latestMacRelease()](../UpdateChecker/latestmacrelease.md#sym-aboutwindow-updatechecker-latestmacrelease-method-sig1)

```mermaid
flowchart LR
    N0["UpdateChecker.isNewer(_:than:)"]
    THIS --> N0
    N1["UpdateChecker.latestMacRelease()"]
    THIS --> N1
    THIS["AboutModel.check()"]
```
