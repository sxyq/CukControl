<a id="sym-monitorcomponents-portinspectorview-status-getter-sig1"></a>
# `PortInspectorView.status`

**签名：** `private var status: String { get }`<br>
**源码：** [MonitorComponents.swift:31–37](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L31-L37)

**职责：** 生成端口连接、读数、合并、供电与空载状态文案。
**结果：** String。
**边界：** 合并乘客状态先于 enabled 判断。

```mermaid
flowchart TD
    N0["断连返回 snapshot.status"]
    N1["无读数显示等待"]
    N2["合并乘客显示 C3+A 共用通道及空载/输出"]
    N3["disabled 显示输出关闭"]
    N4["否则显示空载/输出"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```
