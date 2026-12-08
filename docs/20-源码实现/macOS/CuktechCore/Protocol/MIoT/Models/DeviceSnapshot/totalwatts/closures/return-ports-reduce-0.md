<a id="sym-models-devicesnapshot-totalwatts-closure-return-ports-reduce-0-closure-sig1"></a>
# `return ports reduce 0`

**源码：** [Models.swift:206–210](../../../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L206-L210)
**触发：** `pairMerged` 为 true 时，`reduce` 遍历每个 PortSlot。<br>
**行为：** 对合并快照累计工作端口，略过乘客。
**捕获：** `owner` 局部值与当前 DeviceSnapshot 的 ports/工作状态查询。
