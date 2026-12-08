<a id="sym-devicesession-devicesession-backoffseconds-error-method-sig1"></a>
# `DeviceSession.backoffSeconds(_:error:)`

**签名：** `private func backoffSeconds(_ failures: Int, error: Error) -> TimeInterval`<br>
**源码：** [DeviceSession.swift:793–802](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L793-L802)

**职责：** 按认证失败与其他错误计算指数退避。
**结果：** 返回TimeInterval。
**状态 / 副作用：** 不写状态。
**边界：** 认证最大80秒；其他错误最大8秒。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["仅MibleError.authentication分类为认证"]
    N1["指数max(failures-1,0)，分别封顶4/2"]
    N2["乘基数5/2秒"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[DeviceSession.start()](start.md#sym-devicesession-devicesession-start-method-sig1)
