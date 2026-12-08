<a id="sym-httptransport-urlsessiontransport-deinit-deinitializer-sig1"></a>
# `URLSessionTransport.deinit`

**签名：** `deinit`<br>
**源码：** [HTTPTransport.swift:70–72](../../../../../../../src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#L70-L72)

**职责：** 实例销毁时结束 URLSession 生命周期。
**结果：** 无返回与错误。；CSV 返回语义：Void (implicit)

**流程：** 调用 finishTasksAndInvalidate。
**状态 / 副作用：** 停止接收新任务并让已有任务收尾。
**边界：** 只在对象释放时发生。
**并发：** 析构时同步调用；无 Actor。
