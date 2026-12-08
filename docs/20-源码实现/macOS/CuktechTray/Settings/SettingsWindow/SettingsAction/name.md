<a id="sym-settingswindow-settingsaction-name-getter-sig1"></a>
# `SettingsAction.name`

**签名：** `var name: String { get }`<br>
**源码：** [SettingsWindow.swift:21–32](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L21-L32)

**职责：** 按枚举 case 生成日志名称；协议与倒计时动作拼接端口名和能力/操作标签。
**结果：** String；不抛错。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** switch self {；case .reload: return &quot;读取设置&quot;；case .screenTimeout: return &quot;息屏时间&quot
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L21–L32 顺序：<code>var name: String {"]
    N1["switch self {"]
    N2["case .reload: return &quot"]
    N3["读取设置&quot"]
    N4["…"]
    N5["case .protocolCap(let p, let c, _): return &quot"]
    N6["\(PortData.portName(p)) \(c.label)&quot"]
    N7["case .countdown(let p, _): return &quot"]
    N8["\(PortData.portName(p)) 定时断电&quot"]
    N9["</code>"]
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

## 相关实现
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
