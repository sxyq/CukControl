<a id="sym-httptransport-redirectblocker-urlsession-task-willperformhttpredirection-newrequest-completionhandler-method-sig1"></a>
# `RedirectBlocker.urlSession(_:task:willPerformHTTPRedirection:newRequest:completionHandler:)`

**签名：** `func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void)`<br>
**源码：** [HTTPTransport.swift:112–118](../../../../../../../src/macos/Sources/CuktechCore/Account/HTTPTransport.swift#L112-L118)

**职责：** 让调用方取得 3xx 响应，不让 URLSession 自动跳转。
**结果：** 无返回/抛错；通过 completionHandler(nil) 决定不跟随。；CSV 返回语义：Void)

**流程：** 直接调用完成回调并传 nil。
**状态 / 副作用：** 改变重定向处理结果。
**边界：** 仅处理框架的重定向事件。
**并发：** 由 URLSession delegate queue 调用；非 Actor。
