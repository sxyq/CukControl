<a id="sym-devicesession-devicesession-setcountdown-port-minutes-method-sig1"></a>
# `DeviceSession.setCountdown(port:minutes:)`

**签名：** `public func setCountdown(port: Int, minutes: Int) async throws`<br>
**源码：** [DeviceSession.swift:551–557](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L551-L557)

**职责：** 设置或取消端口分钟倒计时。
**状态 / 副作用：** 更新deviceSettings.countdowns。
**边界：** 0取消；固件回读可能为剩余时间，不要求等于请求。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["校验范围"]
    N1["PIID=8+port写入strict=false"]
    N2["成功更新数组对应项"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 被调者：[DeviceSession.writeSetting(piid:value:name:strict:)](writesetting-piid-value-name-strict.md#sym-devicesession-devicesession-writesetting-piid-value-name-strict-method-sig1)
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.writeSetting(piid:value:name:strict:)"]
    THIS --> N0
    N1["PortData.portName(_:)"]
    THIS --> N1
    THIS["DeviceSession.setCountdown(port:minutes:)"]
```

**需求：** [R-09](../../../../../../10-需求/产品需求索引.md)
