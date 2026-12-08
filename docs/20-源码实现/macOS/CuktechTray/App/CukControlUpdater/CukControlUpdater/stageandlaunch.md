<a id="sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-method-sig1"></a>
# `CukControlUpdater.stageAndLaunch(_:)`

**签名：** `private static func stageAndLaunch(_ release: UpdateChecker.Release) async throws`<br>
**源码：** [CukControlUpdater.swift:51–100](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L51-L100)

**职责：** 下载、验证并把安装任务交给 helper。
**状态 / 副作用：** 网络下载、创建/删除暂存数据、启动子进程、请求退出。未交接时 defer 删除 work；URLSession 失效并移除 zip。
**边界：** release 无 URL/digest、HTTP 非 200、摘要不符、版本或 bundle ID 不符均报错。
**并发：** 异步 URLSession；成功交接后 helper 接管 work。

```mermaid
flowchart TD
    N0["验证资产与摘要格式"]
    N1["在当前 bundle 同目录建随机 work"]
    N2["ephemeral URLSession 下载且设请求/资源超时"]
    N3["要求 HTTP 200"]
    N4["sha256 逐块读取并比对"]
    N5["ditto 解压"]
    N6["比对版本与 bundle id"]
    N7["verifyPublisher"]
    N8["用当前 executable 以 --apply-update 启 helper"]
    N9["标记 handedOff 并在主线程 terminate"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
    N7 --> N8
    N8 --> N9
```

## 闭包
- [await-mainactor-run](stageandlaunch/closures/await-mainactor-run.md#sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-closure-await-mainactor-run-closure-sig1)

## 相关实现
- 调用者：[CukControlUpdater.downloadAndInstall(_:)](downloadandinstall.md#sym-cukcontrolupdater-cukcontrolupdater-downloadandinstall-method-sig1)
- 被调者：[CukControlUpdater.failure(_:)](failure.md#sym-cukcontrolupdater-cukcontrolupdater-failure-method-sig1)
- 被调者：[CukControlUpdater.run(_:timeout:operation:)](run-timeout-operation.md#sym-cukcontrolupdater-cukcontrolupdater-run-timeout-operation-method-sig1)
- 被调者：[CukControlUpdater.sha256(of:)](sha256-of.md#sym-cukcontrolupdater-cukcontrolupdater-sha256-of-method-sig1)
- 被调者：[CukControlUpdater.stageAndLaunch(_:).closure@await-mainactor-run](stageandlaunch/closures/await-mainactor-run.md#sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-closure-await-mainactor-run-closure-sig1)
- 被调者：[CukControlUpdater.verifyPublisher(_:)](verifypublisher.md#sym-cukcontrolupdater-cukcontrolupdater-verifypublisher-method-sig1)

```mermaid
flowchart LR
    N0["CukControlUpdater.downloadAndInstall(_:)"]
    N0 --> THIS
    N1["CukControlUpdater.failure(_:)"]
    THIS --> N1
    N2["CukControlUpdater.run(_:timeout:operation:)"]
    THIS --> N2
    N3["CukControlUpdater.sha256(of:)"]
    THIS --> N3
    N4["CukControlUpdater.verifyPublisher(_:)"]
    THIS --> N4
    THIS["CukControlUpdater.stageAndLaunch(_:)"]
```
