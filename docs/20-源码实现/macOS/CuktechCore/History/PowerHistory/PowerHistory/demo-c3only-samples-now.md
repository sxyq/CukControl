<a id="sym-powerhistory-powerhistory-demo-c3only-samples-now-method-sig1"></a>
# `PowerHistory.demo(c3Only:samples:now:)`

**签名：** `public static func demo(c3Only: Bool = false, samples: Int = 180, now: Double? = nil) -> PowerHistory`<br>
**源码：** [PowerHistory.swift:247–278](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L247-L278)

**职责：** 创建确定性演示曲线。
**结果：** 固定 seed，n 至少 2；生成 n+1 个从 base 向前排列点；依 c3Only 生成正弦/扰动功率并更新 lastT/revision。
**状态 / 副作用：** 修改局部 seed、分配 points。
**边界：** 演示数据，不是测量值；瓦数至 0.1。

```mermaid
flowchart TD
    N0["固定 seed，n 至少 2"]
    N1["生成 n+1 个从 base 向前排列点"]
    N2["依 c3Only 生成正弦/扰动功率并更新 lastT/revision"]
    N0 --> N1
    N1 --> N2
```

**测试：** [testDemo · PowerHistoryTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift)
