<a id="sym-capture-captureresult-duration-method-sig1"></a>
# `CaptureResult.duration(_:)`

**签名：** `public static func duration(_ seconds: Double) -> String`<br>
**源码：** [Capture.swift:474–483](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L474-L483)

**职责：** 把秒数格式化为中文时长。
**结果：** 四舍五入并截负值为零；依次按秒、分钟/秒、小时/分钟输出。
**状态 / 副作用：** 字符串构造。
**边界：** 小时级舍弃剩余秒；输入单位秒。

## 相关实现
- 调用者：[CaptureResult.activeDurationText](activedurationtext.md#sym-capture-captureresult-activedurationtext-getter-sig1)
- 调用者：[CaptureResult.totalDurationText](totaldurationtext.md#sym-capture-captureresult-totaldurationtext-getter-sig1)
- 调用者：[PanelModel.captureHeadline](../../../../CuktechTray/Dashboard/PanelView/PanelModel/captureheadline.md#sym-panelview-panelmodel-captureheadline-getter-sig1)

```mermaid
flowchart LR
    N0["CaptureResult.activeDurationText"]
    N0 --> THIS
    N1["CaptureResult.totalDurationText"]
    N1 --> THIS
    N2["PanelModel.captureHeadline"]
    N2 --> THIS
    THIS["CaptureResult.duration(_:)"]
```

**测试：** [testResultFormatting · CaptureTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/CaptureTests.swift)
