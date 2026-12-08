<a id="sym-aboutwindow-updatechecker-fetchlatestmacrelease-method-sig1"></a>
# `UpdateChecker.fetchLatestMacRelease()`

**签名：** `private static func fetchLatestMacRelease() async -> Outcome`<br>
**源码：** [AboutWindow.swift:48–100](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L48-L100)

**职责：** 筛出仓库已发布的最新 macOS zip。
**结果：** 不抛错；网络、HTTP、JSON、限流和无包状态成为 failed(String)。
**状态 / 副作用：** 向 GitHub 公开 API 发 HTTPS 请求；不写本机文件。
**边界：** 403 可读取 x-ratelimit-reset；非 200、非 HTTP、解析失败和无效资产均有独立失败文字。
**并发：** 由 Request actor 合并并发；URLSession task 至函数返回。

```mermaid
flowchart TD
    N0["GET releases API，15 秒请求超时"]
    N1["检查 HTTP 响应"]
    N2["解析最多 20 个 release"]
    N3["略过 draft/prerelease"]
    N4["按文件名、https URL 主机/路径及 sha256 摘要格式过滤资产"]
    N5["解析版本并保留最大版本"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 调用者：[UpdateChecker.Request.latest()](Request/latest.md#sym-aboutwindow-updatechecker-request-latest-method-sig1)
- 调用者：[UpdateChecker.Request.latest().closure@let-task-task](Request/latest/closures/let-task-task.md#sym-aboutwindow-updatechecker-request-latest-closure-let-task-task-closure-sig1)
- 被调者：[UpdateChecker.isNewer(_:than:)](isnewer-than.md#sym-aboutwindow-updatechecker-isnewer-than-method-sig1)
- 被调者：[UpdateChecker.macVersion(inAssetName:)](macversion-inassetname.md#sym-aboutwindow-updatechecker-macversion-inassetname-method-sig1)

```mermaid
flowchart LR
    N0["Request.latest()"]
    N0 --> THIS
    N1["UpdateChecker.isNewer(_:than:)"]
    THIS --> N1
    N2["UpdateChecker.macVersion(inAssetName:)"]
    THIS --> N2
    THIS["UpdateChecker.fetchLatestMacRelease()"]
```
