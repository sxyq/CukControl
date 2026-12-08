<a id="sym-cukcontrolupdater-cukcontrolupdater-sha256-of-method-sig1"></a>
# `CukControlUpdater.sha256(of:)`

**签名：** `private static func sha256(of url: URL) throws -> String`<br>
**源码：** [CukControlUpdater.swift:162–168](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L162-L168)

**职责：** 计算下载 zip 的 SHA-256 摘要。
**结果：** 小写十六进制 String；文件读取错误抛出。
**状态 / 副作用：** 顺序读取文件。
**边界：** 空文件得到空输入摘要；读取异常抛出。
**并发：** 同步执行于异步 stageAndLaunch 所在任务；句柄函数结束关闭。

```mermaid
flowchart TD
    N0["打开 FileHandle"]
    N1["每次读最多 1 MiB"]
    N2["更新 CryptoKit SHA256"]
    N3["输出十六进制并 defer 关闭"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [return-hash-finalize-map](sha256-of/closures/return-hash-finalize-map.md#sym-cukcontrolupdater-cukcontrolupdater-sha256-of-closure-return-hash-finalize-map-closure-sig1)

## 相关实现
- 调用者：[CukControlUpdater.stageAndLaunch(_:)](stageandlaunch.md#sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-method-sig1)
- 被调者：[CukControlUpdater.sha256(of:).closure@return-hash-finalize-map](sha256-of/closures/return-hash-finalize-map.md#sym-cukcontrolupdater-cukcontrolupdater-sha256-of-closure-return-hash-finalize-map-closure-sig1)
