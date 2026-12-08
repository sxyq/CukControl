# `CaptureAccumulator`

源码：[Capture.swift:183–316](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L183-L316)

## 属性
- `sampleCount`
- `energyWh`
- `outputEnergyWh`
- `outputChargeMAh`
- `peakPower`
- `effectiveSeconds`
- `voltageChanges`
- `minVoltage`
- `maxVoltage`
- `peakCurrent`
- `voltSeconds`
- `ampSeconds`
- `lastVoltage`
- `lastCurrent`
- `lastPower`
- `lastSampleAt`
- `firstActiveAt`
- `lastActiveAt`
- `sharedChannelSeen`
- `containsSharedChannel`
- `samples`
- `sampleCap`
- `maximumSampleGap`
- `hasCompleteSamples`
- `prev`
- `firstSampleAt`
- `averagePower`
- `averageVoltage`
- `averageCurrent`
- `isActive`
- `hasAnyData`

## 嵌套类型
- [CodingKeys](CodingKeys/README.md)

## 实现入口
- [outputEnergyWh](outputenergywh.md#sym-capture-captureaccumulator-outputenergywh-getter-sig1)
- [outputChargeMAh](outputchargemah.md#sym-capture-captureaccumulator-outputchargemah-getter-sig1)
- [containsSharedChannel](containssharedchannel.md#sym-capture-captureaccumulator-containssharedchannel-getter-sig1)
- [hasCompleteSamples](hascompletesamples.md#sym-capture-captureaccumulator-hascompletesamples-getter-sig1)
- [init(startedAt:)](init-startedat.md#sym-capture-captureaccumulator-init-startedat-initializer-sig1)
- [statistics(in:)](statistics-in.md#sym-capture-captureaccumulator-statistics-in-method-sig1)
- [cumulativeOutput()](cumulativeoutput.md#sym-capture-captureaccumulator-cumulativeoutput-method-sig1)
- [averagePower](averagepower.md#sym-capture-captureaccumulator-averagepower-getter-sig1)
- [averageVoltage](averagevoltage.md#sym-capture-captureaccumulator-averagevoltage-getter-sig1)
- [averageCurrent](averagecurrent.md#sym-capture-captureaccumulator-averagecurrent-getter-sig1)
- [isActive](isactive.md#sym-capture-captureaccumulator-isactive-getter-sig1)
- [hasAnyData](hasanydata.md#sym-capture-captureaccumulator-hasanydata-getter-sig1)
- [add(_:at:elapsed:sharedPassenger:)](add-at-elapsed-sharedpassenger.md#sym-capture-captureaccumulator-add-at-elapsed-sharedpassenger-method-sig1)
