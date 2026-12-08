# `CaptureStatistics`

源码：[Capture.swift:68–150](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L68-L150)

所选相对秒数区间的实测输出；缺测、负值断点与输出/共用通道切换之间不补值。

## 属性
- `outputEnergyWh`
- `outputChargeMAh`
- `observedSeconds`
- `effectiveSeconds`
- `totalSeconds`
- `sampleCount`
- `peakPower`
- `containsSharedChannel`
- `missingSeconds`
- `idleSeconds`
- `averagePower`

## 实现入口
- [missingSeconds](missingseconds.md#sym-capture-capturestatistics-missingseconds-getter-sig1)
- [idleSeconds](idleseconds.md#sym-capture-capturestatistics-idleseconds-getter-sig1)
- [averagePower](averagepower.md#sym-capture-capturestatistics-averagepower-getter-sig1)
- [init(samples:in:maximumGap:)](init-samples-in-maximumgap.md#sym-capture-capturestatistics-init-samples-in-maximumgap-initializer-sig1)
- [accumulate(_:index:in:maximumGap:)](accumulate-index-in-maximumgap.md#sym-capture-capturestatistics-accumulate-index-in-maximumgap-method-sig1)
