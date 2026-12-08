<a id="sym-models-wattstyle-port-method-sig1"></a>
# `WattStyle.port(_:)`

**签名：** `public static func port(_ w: Double) -> RGB`<br>
**源码：** [Models.swift:25–31](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L25-L31)

**职责：** 将单口功率映射到状态色。
**结果：** RGB；不抛错。；CSV 返回语义：RGB

**流程：** 阈值依序 80、40、20、0.05 W 返回红、黄、绿、蓝、灰。
**边界：** 比较边界为 >=80/40/20、>0.05；其余灰。

**测试：** [testWattBuckets · ModelsTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/ModelsTests.swift)
