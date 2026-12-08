<a id="sym-capture-captureresult-id-getter-sig1"></a>
# `CaptureResult.id`

**签名：** `public var id: String { get }`<br>
**源码：** [Capture.swift:350–353](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L350-L353)

**职责：** 生成记录 ID。
**结果：** 拼开始 epoch 秒与端口；有设备地址时先保留 hex 字符并加前缀。
**状态 / 副作用：** 字符串构造。
**边界：** 无地址用时间/端口；无额外唯一性随机值。

## 闭包
- [return-deviceaddress-map](id/closures/return-deviceaddress-map.md#sym-capture-captureresult-id-closure-return-deviceaddress-map-closure-sig1)

## 相关实现
- 被调者：[CaptureResult.id.closure@return-deviceaddress-map](id/closures/return-deviceaddress-map.md#sym-capture-captureresult-id-closure-return-deviceaddress-map-closure-sig1)
