<a id="sym-wizardwindow-wizardview-body-getter-sig1"></a>
# `WizardView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [WizardWindow.swift:220–283](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L220-L283)

**职责：** 按 step 构建欢迎、扫码、设备选择或完成页，并呈现错误、手动输入 sheet 和关闭按钮。
**状态 / 副作用：** 源码可见写入/调用：if let error = model.error {；if let error = model.error { Text(error).font(Theme.small).foregroundStyle(.red) }；Button(&quot;取消&quot;) { manual = false }
**边界：** switch model.step {；case .welcome: welcome；case .login: login

```mermaid
flowchart TD
    N0["显示应用图标和目标说明"]
    N1["ScrollView 按 step 切子页并附 error"]
    N2["底栏处理手动模式与关闭/返回"]
    N3["sheet 中提交手动凭据，成功才关闭 sheet"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [vstack-alignment-leading-spacing-20](body/closures/vstack-alignment-leading-spacing-20.md#sym-wizardwindow-wizardview-body-closure-vstack-alignment-leading-spacing-20-closure-sig1)
- [sheet-ispresented-manual](body/closures/sheet-ispresented-manual.md#sym-wizardwindow-wizardview-body-closure-sheet-ispresented-manual-closure-sig1)

## 相关实现
- 被调者：[WizardView.body.closure@sheet-ispresented-manual](body/closures/sheet-ispresented-manual.md#sym-wizardwindow-wizardview-body-closure-sheet-ispresented-manual-closure-sig1)
- 被调者：[WizardView.body.closure@vstack-alignment-leading-spacing-20](body/closures/vstack-alignment-leading-spacing-20.md#sym-wizardwindow-wizardview-body-closure-vstack-alignment-leading-spacing-20-closure-sig1)
