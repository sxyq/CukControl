<a id="sym-cukcontrolupdater-updategate-acquire-method-sig1"></a>
# `UpdateGate.acquire()`

**签名：** `func acquire() -> Bool`<br>
**源码：** [CukControlUpdater.swift:12–16](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L12-L16)

**职责：** 排除同进程重复更新。
**结果：** 活动时 false；否则占用并 true；不抛错。
**状态 / 副作用：** 改 actor 字段 active。
**边界：** 单进程单个更新。
**并发：** actor 隔离串行处理。

```mermaid
flowchart TD
    N0["读取 active"]
    N1["已占用则返回 false"]
    N2["否则置 true"]
    N0 --> N1
    N1 --> N2
```
