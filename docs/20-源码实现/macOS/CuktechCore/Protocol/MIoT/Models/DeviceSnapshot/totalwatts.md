<a id="sym-models-devicesnapshot-totalwatts-getter-sig1"></a>
# `DeviceSnapshot.totalWatts`

**签名：** `public var totalWatts: Double { get }`<br>
**源码：** [Models.swift:203–211](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L203-L211)

**职责：** 聚合四口功率，并对 C3+A 合并值只计一次。
**结果：** Double，单位 W；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 未合并时逐槽累加工作 watts；合并时跳过非 owner 的组合端口并累加其余工作端口。
**边界：** idle/未读端口不计；共用 pair 只计 owner。

## 闭包
- [guard-pairmerged-else-return-ports-reduce-0](totalwatts/closures/guard-pairmerged-else-return-ports-reduce-0.md#sym-models-devicesnapshot-totalwatts-closure-guard-pairmerged-else-return-ports-reduce-0-closure-sig1)
- [return-ports-reduce-0](totalwatts/closures/return-ports-reduce-0.md#sym-models-devicesnapshot-totalwatts-closure-return-ports-reduce-0-closure-sig1)

## 相关实现
- 被调者：[DeviceSnapshot.isWorking(_:)](isworking.md#sym-models-devicesnapshot-isworking-method-sig1)
- 被调者：[DeviceSnapshot.totalWatts.closure@guard-pairmerged-else-return-ports-reduce-0](totalwatts/closures/guard-pairmerged-else-return-ports-reduce-0.md#sym-models-devicesnapshot-totalwatts-closure-guard-pairmerged-else-return-ports-reduce-0-closure-sig1)
- 被调者：[DeviceSnapshot.totalWatts.closure@return-ports-reduce-0](totalwatts/closures/return-ports-reduce-0.md#sym-models-devicesnapshot-totalwatts-closure-return-ports-reduce-0-closure-sig1)
