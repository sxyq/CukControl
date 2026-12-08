<a id="sym-miblesession-miblesession-handlenotification-method-sig1"></a>
# `MibleSession.handleNotification(_:_:)`

**签名：** `public func handleNotification(_ channel: MibleChannel, _ data: [UInt8])`<br>
**源码：** [MibleSession.swift:163–165](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L163-L165)

**职责：** 把 BLE 通知转交给对应通道队列。

**流程：** queues[channel]?.push(data)。
**状态 / 副作用：** 追加通知。
**边界：** 同步入口；未知 channel 无队列时不处理。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

**测试：** [testBadTagDoesNotAdvanceDeviceCounter · MibleSessionTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift)
