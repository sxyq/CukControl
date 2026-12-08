<a id="sym-capturetraceview-capturemetric-unit-getter-sig1"></a>
# `CaptureMetric.unit`

**签名：** `var unit: String { get }`<br>
**源码：** [CaptureTraceView.swift:9–11](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L9-L11)

**职责：** 返回当前指标的纵轴单位
**结果：** 功率 W、电压 V、电流 A、能量 Wh、电量 mAh；无错误；无抛出

**流程：** 按指标 case 映射单位
**状态 / 副作用：** 无
**边界：** 仅五种枚举值
