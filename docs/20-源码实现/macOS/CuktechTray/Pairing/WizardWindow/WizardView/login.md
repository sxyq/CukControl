<a id="sym-wizardwindow-wizardview-login-getter-sig1"></a>
# `WizardView.login`

**签名：** `private var login: some View { get }`<br>
**源码：** [WizardWindow.swift:330–358](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L330-L358)

**职责：** 按二维码是否过期显示二维码、等待/错误状态及重新生成按钮。
**状态 / 副作用：** 源码可见写入/调用：let expired = model.qrExpiresAt.map { $0 &lt;= context.date } ?? false；if let image = model.qrImage, !expired {；if let expiry = model.qrExpiresAt, !expired {
**边界：** if let image = model.qrImage, !expired {；if let expiry = model.qrExpiresAt, !expired {
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
- [timelineview-periodic-from-now-by-1](login/closures/timelineview-periodic-from-now-by-1.md#sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-sig1)

## 相关实现
- 被调者：[WizardView.login.closure@timelineview-periodic-from-now-by-1](login/closures/timelineview-periodic-from-now-by-1.md#sym-wizardwindow-wizardview-login-closure-timelineview-periodic-from-now-by-1-closure-sig1)
