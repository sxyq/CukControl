# `XiaomiClient`

源码：[XiaomiClient.swift:99–636](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L99-L636)

小米云账号客户端：扫码登录 -> 换 serviceToken -> 列设备 -> 取蓝牙 beaconkey。  登录流程逐跳读取 Set-Cookie 中的 serviceToken，因此由客户端维护 cookie 表， 不使用 URLSession 的 cookie 容器。

## 属性
- `targetProductID`
- `regionOrder`
- `loginEndpoint`
- `cuktechHints`
- `bleHints`
- `homeRoomData`
- `userId`
- `ssecurity`
- `serviceToken`
- `server`
- `lastError`
- `location`
- `cookies`
- `transport`
- `agent`
- `deviceId`
- `logger`
- `isLoggedIn`

## 嵌套类型
- [RawDevice](RawDevice/README.md)

## 实现入口
- [serverURL(_:)](serverurl.md#sym-xiaomiclient-xiaomiclient-serverurl-method-sig1)
- [init(transport:agent:deviceId:logger:)](init-transport-agent-deviceid-logger.md#sym-xiaomiclient-xiaomiclient-init-transport-agent-deviceid-logger-initializer-sig1)
- [isLoggedIn](isloggedin.md#sym-xiaomiclient-xiaomiclient-isloggedin-getter-sig1)
- [log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)
- [send(_:)](send.md#sym-xiaomiclient-xiaomiclient-send-method-sig1)
- [cookie(_:)](cookie.md#sym-xiaomiclient-xiaomiclient-cookie-method-sig1)
- [cookieHeader()](cookieheader.md#sym-xiaomiclient-xiaomiclient-cookieheader-method-sig1)
- [escape(_:)](escape.md#sym-xiaomiclient-xiaomiclient-escape-method-sig1)
- [buildQrRequestURL(millis:)](buildqrrequesturl-millis.md#sym-xiaomiclient-xiaomiclient-buildqrrequesturl-millis-method-sig1)
- [requestQr()](requestqr.md#sym-xiaomiclient-xiaomiclient-requestqr-method-sig1)
- [parseTTL(_:)](parsettl.md#sym-xiaomiclient-xiaomiclient-parsettl-method-sig1)
- [downloadQrImage(_:)](downloadqrimage.md#sym-xiaomiclient-xiaomiclient-downloadqrimage-method-sig1)
- [waitForScan(_:)](waitforscan.md#sym-xiaomiclient-xiaomiclient-waitforscan-method-sig1)
- [finishLogin(_:)](finishlogin.md#sym-xiaomiclient-xiaomiclient-finishlogin-method-sig1)
- [followLocation(_:)](followlocation.md#sym-xiaomiclient-xiaomiclient-followlocation-method-sig1)
- [callApi(region:path:dataJson:)](callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)
- [devices()](devices.md#sym-xiaomiclient-xiaomiclient-devices-method-sig1)
- [pickRegion()](pickregion.md#sym-xiaomiclient-xiaomiclient-pickregion-method-sig1)
- [collectDevices(region:homes:)](collectdevices-region-homes.md#sym-xiaomiclient-xiaomiclient-collectdevices-region-homes-method-sig1)
- [buildDevice(_:region:)](builddevice-region.md#sym-xiaomiclient-xiaomiclient-builddevice-region-method-sig1)
- [fetchBeaconKeyToken(region:did:)](fetchbeaconkeytoken-region-did.md#sym-xiaomiclient-xiaomiclient-fetchbeaconkeytoken-region-did-method-sig1)
- [saveSession(to:)](savesession-to.md#sym-xiaomiclient-xiaomiclient-savesession-to-method-sig1)
- [loadSession(from:)](loadsession-from.md#sym-xiaomiclient-xiaomiclient-loadsession-from-method-sig1)
- [firstNonEmpty(_:_:)](firstnonempty.md#sym-xiaomiclient-xiaomiclient-firstnonempty-method-sig1)
- [parseFlatJson(_:)](parseflatjson.md#sym-xiaomiclient-xiaomiclient-parseflatjson-method-sig1)
- [hasValue(_:)](hasvalue.md#sym-xiaomiclient-xiaomiclient-hasvalue-method-sig1)
- [isCodeZero(_:)](iscodezero.md#sym-xiaomiclient-xiaomiclient-iscodezero-method-sig1)
- [extractDeviceList(_:)](extractdevicelist.md#sym-xiaomiclient-xiaomiclient-extractdevicelist-method-sig1)
- [isCuktech(_:)](iscuktech.md#sym-xiaomiclient-xiaomiclient-iscuktech-method-sig1)
- [looksBle(_:)](looksble.md#sym-xiaomiclient-xiaomiclient-looksble-method-sig1)
- [parseFields(_:)](parsefields.md#sym-xiaomiclient-xiaomiclient-parsefields-method-sig1)
- [sleep(_:)](sleep.md#sym-xiaomiclient-xiaomiclient-sleep-method-sig1)
