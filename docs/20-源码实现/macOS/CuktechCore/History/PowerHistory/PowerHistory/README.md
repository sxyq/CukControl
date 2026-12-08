# `PowerHistory`

源码：[PowerHistory.swift:68–279](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L68-L279)

实时曲线的内存数据。长期数据由单口采集记录保存，可重新查看与导出。  容量：1 Hz × 30 分钟 = 1800 点，到顶丢最老的。时间戳用 systemUptime（单调时钟）， 不用 Date：改系统时间、夏令时都不会让曲线打结。

## 属性
- `capacity`
- `minStep`
- `points`
- `firstPoint`
- `lastT`
- `lastReadAt`
- `revision`
- `now`
- `count`
- `latestTime`
- `contentRevision`
- `storageCount`

## 实现入口
- [init()](init.md#sym-powerhistory-powerhistory-init-initializer-sig1)
- [now](now.md#sym-powerhistory-powerhistory-now-getter-sig1)
- [count](count.md#sym-powerhistory-powerhistory-count-getter-sig1)
- [latestTime](latesttime.md#sym-powerhistory-powerhistory-latesttime-getter-sig1)
- [contentRevision](contentrevision.md#sym-powerhistory-powerhistory-contentrevision-getter-sig1)
- [storageCount](storagecount.md#sym-powerhistory-powerhistory-storagecount-getter-sig1)
- [clear()](clear.md#sym-powerhistory-powerhistory-clear-method-sig1)
- [add(_:maximumGap:)](add-maximumgap.md#sym-powerhistory-powerhistory-add-maximumgap-method-sig1)
- [add(_:at:maximumGap:)](add-at-maximumgap.md#sym-powerhistory-powerhistory-add-at-maximumgap-method-sig1)
- [snapshot(_:at:)](snapshot-at.md#sym-powerhistory-powerhistory-snapshot-at-method-sig1)
- [statistics(port:in:maximumGap:)](statistics-port-in-maximumgap.md#sym-powerhistory-powerhistory-statistics-port-in-maximumgap-method-sig1)
- [chartOutput(port:windowStart:maximumGap:)](chartoutput-port-windowstart-maximumgap.md#sym-powerhistory-powerhistory-chartoutput-port-windowstart-maximumgap-method-sig1)
- [chartProjection(_:at:)](chartprojection-at.md#sym-powerhistory-powerhistory-chartprojection-at-method-sig1)
- [cumulativeOutput(port:maximumGap:)](cumulativeoutput-port-maximumgap.md#sym-powerhistory-powerhistory-cumulativeoutput-port-maximumgap-method-sig1)
- [portSamples(_:)](portsamples.md#sym-powerhistory-powerhistory-portsamples-method-sig1)
- [demo(c3Only:samples:now:)](demo-c3only-samples-now.md#sym-powerhistory-powerhistory-demo-c3only-samples-now-method-sig1)
