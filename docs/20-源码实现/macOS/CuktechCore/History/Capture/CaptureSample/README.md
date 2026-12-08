# `CaptureSample`

源码：[Capture.swift:15–65](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L15-L65)

一次「单口采集」的累计过程：每秒一个采样点，按实际时间间隔积分成 Wh。  关于电压档位切换：设备会随协议协商在 5V/9V/15V/20V 之间跳，同一个 1 秒区间里 前后两点电压可能差好几伏。这时候**不能**按梯形平均——5V→20V 的算术平均是 12.5V，而设备其实是一瞬间切过去的，直接平均会把这一秒的能量算高一倍多。 所以只在「同档位」（电压差 < 0.35V，留出 0.1V 分辨率的抖动余量）时用梯形， 电压明显跳变的那一段按跳变**前**的功率走完，等下一段再按新档位累计。  一个逐秒采样点，供采集曲线、记录与 CSV 使用。  `t` 是相对采集开始的秒数（不是绝对时间）：导出去做图时横轴从 0 起最省事， 绝对时间只出现在文件名和摘要里。

## 属性
- `id`
- `t`
- `voltage`
- `current`
- `power`
- `live`
- `state`
- `sharedPassenger`
- `maximumInterval`
- `isSharedChannel`

## 嵌套类型
- [CodingKeys](CodingKeys/README.md)

## 实现入口
- [id](id.md#sym-capture-capturesample-id-getter-sig1)
- [init(t:voltage:current:power:live:state:sharedPassenger:)](init-t-voltage-current-power-live-state-sharedpassenger.md#sym-capture-capturesample-init-t-voltage-current-power-live-state-sharedpassenger-initializer-sig1)
- [isSharedChannel](issharedchannel.md#sym-capture-capturesample-issharedchannel-getter-sig1)
- [integral(to:in:maximumGap:)](integral-to-in-maximumgap.md#sym-capture-capturesample-integral-to-in-maximumgap-method-sig1)
