<a id="sym-xiaomiclient-xiaomiclient-sleep-method-sig1"></a>
# `XiaomiClient.sleep(_:)`

**签名：** `static func sleep(_ seconds: TimeInterval) async throws`<br>
**源码：** [XiaomiClient.swift:714–716](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L714-L716)

**职责：** 按秒挂起任务。

**流程：** 秒转纳秒并 await Task.sleep。
**状态 / 副作用：** 任务挂起。
**边界：** 取消错误传播；调用点传正值。

## 相关实现
- 调用者：[XiaomiClient.waitForScan(_:)](waitforscan.md#sym-xiaomiclient-xiaomiclient-waitforscan-method-sig1)
