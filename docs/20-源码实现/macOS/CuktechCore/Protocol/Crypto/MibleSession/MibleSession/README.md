# `MibleSession`

源码：[MibleSession.swift:122–550](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L122-L550)

小米 MIoT BLE (mible) 会话：认证握手 + AES-128-CCM 加密帧 + MiOT TLV 命令。 按 MIoT BLE 认证与帧格式建立会话。

## 属性
- `cmdLogin`
- `cmdSendKey`
- `cmdSendInfo`
- `cmdClear`
- `rcvRdy`
- `rcvOk`
- `keepAlive`
- `hkdfInfo`
- `maxFrames`
- `link`
- `token`
- `commandMutex`
- `queues`
- `devKey`
- `appKey`
- `devIv`
- `appIv`
- `sendIt`
- `devItHi`
- `lastDevItLo`
- `miotSeq`
- `authenticated`
- `trace`
- `onPush`

## 实现入口
- [init(link:token:)](init-link-token.md#sym-miblesession-miblesession-init-link-token-initializer-sig1)
- [handleNotification(_:_:)](handlenotification.md#sym-miblesession-miblesession-handlenotification-method-sig1)
- [authenticate()](authenticate.md#sym-miblesession-miblesession-authenticate-method-sig1)
- [recvAuthResponse()](recvauthresponse.md#sym-miblesession-miblesession-recvauthresponse-method-sig1)
- [setupCommandChannel()](setupcommandchannel.md#sym-miblesession-miblesession-setupcommandchannel-method-sig1)
- [drainDevicePush()](draindevicepush.md#sym-miblesession-miblesession-draindevicepush-method-sig1)
- [drainPendingPushes()](drainpendingpushes.md#sym-miblesession-miblesession-drainpendingpushes-method-sig1)
- [sendCommand(siid:piid:value:timeout:writeDeadline:)](sendcommand-siid-piid-value-timeout-writedeadline.md#sym-miblesession-miblesession-sendcommand-siid-piid-value-timeout-writedeadline-method-sig1)
- [receiveResponse(siid:piid:seq:isSet:timeout:)](receiveresponse-siid-piid-seq-isset-timeout.md#sym-miblesession-miblesession-receiveresponse-siid-piid-seq-isset-timeout-method-sig1)
- [decodeInline(_:deadline:)](decodeinline-deadline.md#sym-miblesession-miblesession-decodeinline-deadline-method-sig1)
- [sendEncrypted(_:writeDeadline:)](sendencrypted-writedeadline.md#sym-miblesession-miblesession-sendencrypted-writedeadline-method-sig1)
- [encrypt(_:)](encrypt.md#sym-miblesession-miblesession-encrypt-method-sig1)
- [decrypt(_:)](decrypt.md#sym-miblesession-miblesession-decrypt-method-sig1)
- [read(_:_:)](read.md#sym-miblesession-miblesession-read-method-sig1)
- [randomBytes(_:)](randombytes.md#sym-miblesession-miblesession-randombytes-method-sig1)
- [constantTimeEquals(_:_:)](constanttimeequals.md#sym-miblesession-miblesession-constanttimeequals-method-sig1)
