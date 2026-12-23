<a id="sym-devicesession-devicesession-startcapture-port-onupdate-onfinish-method-sig1"></a>
# `DeviceSession.startCapture(port:onUpdate:onFinish:)`

**签名：** `public func startCapture(port: Int, onUpdate: @escaping @Sendable (CaptureAccumulator) -> Void, onFinish: @escaping @Sendable ([CaptureResult]) async -> Void) -> Bool`<br>
**源码：** [DeviceSession.swift:656–667](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L656-L667)

**职责：** 启动四口采集Task并提供实时/完成回调。
**结果：** 返回Bool；资源、端口或连接条件不满足false，成功启动true。

**流程：** 要求captureTask为空、端口有效、session认证且link连接；设置capturePort并创建弱self Task执行runCapture。
**状态 / 副作用：** 持有capturePort与captureTask。
**边界：** 每个actor同时仅一个采集；Task使用弱self。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 相关实现
- 被调者：[DeviceSession.log(_:)](log.md#sym-devicesession-devicesession-log-method-sig1)
- 被调者：[DeviceSession.runCapture(session:port:onUpdate:onFinish:)](runcapture-session-port-onupdate-onfinish.md#sym-devicesession-devicesession-runcapture-session-port-onupdate-onfinish-method-sig1)
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)

**需求：** [R-11](../../../../../../10-需求/产品需求索引.md)
