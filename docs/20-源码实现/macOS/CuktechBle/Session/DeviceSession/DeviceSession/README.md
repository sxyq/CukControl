# `DeviceSession`

源码：[DeviceSession.swift:8–905](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L8-L905)

负责扫描、连接、认证、串行命令、轮询、推送和采集。快照用于当前设备状态；`onPortHistoryEvent` 逐条交付端口实测事件，包含设备 ID、连接会话、绝对时间、单调时间、采样来源与共用通道归属。推送只更新实际携带的端口。

## 属性
- `snapshot`
- `onSnapshot`
- `onPortHistoryEvent`
- `onLog`
- `onPeripheralIdentified`
- `knownPeripheral`
- `deviceID`
- `connectionSessionID`
- `mac`
- `token`
- `pollInterval`
- `link`
- `mible`
- `running`
- `failures`
- `capturePort`
- `captureTask`
- `transactionBusy`
- `urgentControlCount`
- `controlRevision`
- `urgentWaiters`
- `backgroundWaiters`
- `deviceSettings`

## 嵌套类型
- [TransactionWaiter](TransactionWaiter/README.md)

## 实现入口
- [init(deviceID:mac:token:knownPeripheral:)](init-deviceid-mac-token-knownperipheral.md)
- [isRunning()](isrunning.md#sym-devicesession-devicesession-isrunning-method-sig1)
- [setPollInterval(_:)](setpollinterval.md#sym-devicesession-devicesession-setpollinterval-method-sig1)
- [setLogHandler(_:)](setloghandler.md#sym-devicesession-devicesession-setloghandler-method-sig1)
- [setSnapshotHandler(_:)](setsnapshothandler.md#sym-devicesession-devicesession-setsnapshothandler-method-sig1)
- [setPeripheralHandler(_:)](setperipheralhandler.md#sym-devicesession-devicesession-setperipheralhandler-method-sig1)
- [start()](start.md#sym-devicesession-devicesession-start-method-sig1)
- [stop()](stop.md#sym-devicesession-devicesession-stop-method-sig1)
- [reconnectNow()](reconnectnow.md#sym-devicesession-devicesession-reconnectnow-method-sig1)
- [teardownLink()](teardownlink.md#sym-devicesession-devicesession-teardownlink-method-sig1)
- [dropConnection()](dropconnection.md#sym-devicesession-devicesession-dropconnection-method-sig1)
- [linkOrCreate()](linkorcreate.md#sym-devicesession-devicesession-linkorcreate-method-sig1)
- [rememberPeripheral(_:from:)](rememberperipheral-from.md#sym-devicesession-devicesession-rememberperipheral-from-method-sig1)
- [connectOnce()](connectonce.md#sym-devicesession-devicesession-connectonce-method-sig1)
- [handleLinkLog(_:_:)](handlelinklog.md#sym-devicesession-devicesession-handlelinklog-method-sig1)
- [handlePush(_:from:)](handlepush-from.md#sym-devicesession-devicesession-handlepush-from-method-sig1)
- [refreshPortSwitch(from:)](refreshportswitch-from.md#sym-devicesession-devicesession-refreshportswitch-from-method-sig1)
- [handleDisconnect(_:_:)](handledisconnect.md#sym-devicesession-devicesession-handledisconnect-method-sig1)
- [refreshOnce()](refreshonce.md#sym-devicesession-devicesession-refreshonce-method-sig1)
- [setPortEnabled(_:_:)](setportenabled.md#sym-devicesession-devicesession-setportenabled-method-sig1)
- [closeScheduledPorts(_:deadline:)](closescheduledports-deadline.md#sym-devicesession-devicesession-closescheduledports-deadline-method-sig1)
- [setPortSwitch(_:enabled:deadline:)](setportswitch-enabled-deadline.md#sym-devicesession-devicesession-setportswitch-enabled-deadline-method-sig1)
- [applyPortSwitch(_:)](applyportswitch.md#sym-devicesession-devicesession-applyportswitch-method-sig1)
- [setSceneMode(_:)](setscenemode.md#sym-devicesession-devicesession-setscenemode-method-sig1)
- [reloadSettings()](reloadsettings.md#sym-devicesession-devicesession-reloadsettings-method-sig1)
- [optText](opttext.md#sym-devicesession-devicesession-opttext-method-sig1)
- [setScreenTimeout(_:)](setscreentimeout.md#sym-devicesession-devicesession-setscreentimeout-method-sig1)
- [setIdleScreenOff(_:)](setidlescreenoff.md#sym-devicesession-devicesession-setidlescreenoff-method-sig1)
- [setScreenLock(_:)](setscreenlock.md#sym-devicesession-devicesession-setscreenlock-method-sig1)
- [setUSBLowCurrent(_:)](setusblowcurrent.md#sym-devicesession-devicesession-setusblowcurrent-method-sig1)
- [setLanguage(_:)](setlanguage.md#sym-devicesession-devicesession-setlanguage-method-sig1)
- [setProtocol(_:port:on:)](setprotocol-port-on.md#sym-devicesession-devicesession-setprotocol-port-on-method-sig1)
- [setCountdown(port:minutes:)](setcountdown-port-minutes.md#sym-devicesession-devicesession-setcountdown-port-minutes-method-sig1)
- [writeSetting(piid:value:name:strict:)](writesetting-piid-value-name-strict.md#sym-devicesession-devicesession-writesetting-piid-value-name-strict-method-sig1)
- [startCapture(port:onUpdate:onFinish:)](startcapture-port-onupdate-onfinish.md#sym-devicesession-devicesession-startcapture-port-onupdate-onfinish-method-sig1)
- [stopCapture()](stopcapture.md#sym-devicesession-devicesession-stopcapture-method-sig1)
- [runCapture(session:port:onUpdate:onFinish:)](runcapture-session-port-onupdate-onfinish.md#sym-devicesession-devicesession-runcapture-session-port-onupdate-onfinish-method-sig1)
- [withTransactionLock](withtransactionlock.md#sym-devicesession-devicesession-withtransactionlock-method-sig1)
- [cancelTransactionWaiter(_:)](canceltransactionwaiter.md#sym-devicesession-devicesession-canceltransactionwaiter-method-sig1)
- [resumeNextTransactionWaiter()](resumenexttransactionwaiter.md#sym-devicesession-devicesession-resumenexttransactionwaiter-method-sig1)
- [publish(status:connected:error:)](publish-status-connected-error.md#sym-devicesession-devicesession-publish-status-connected-error-method-sig1)
- [backoffSeconds(_:error:)](backoffseconds-error.md#sym-devicesession-devicesession-backoffseconds-error-method-sig1)
- [log(_:)](log.md#sym-devicesession-devicesession-log-method-sig1)
- [humanize(_:)](humanize.md#sym-devicesession-devicesession-humanize-method-sig1)

`start()` 使用单调时钟推进轮询目标时刻；一轮读取耗时计入周期，超时后跳到下一未来时刻，不立即补发命令。端口采样由 `publishHistorySample` 统一生成事件，真实缺测和断连分别发出边界事件。
