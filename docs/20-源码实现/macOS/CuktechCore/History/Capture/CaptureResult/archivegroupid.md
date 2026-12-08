<a id="sym-capture-captureresult-archivegroupid-getter-sig1"></a>
# `CaptureResult.archiveGroupID`

**签名：** `public var archiveGroupID: String { get }`<br>
**源码：** [Capture.swift:354–357](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L354-L357)

**职责：** 生成同一归档记录组 ID。
**结果：** 拼开始/结束 epoch 秒；有地址时前置原地址。
**状态 / 副作用：** 字符串构造。
**边界：** 无地址仅用时间区间；不规范化地址。

## 闭包
- [return-deviceaddress-map](archivegroupid/closures/return-deviceaddress-map.md#sym-capture-captureresult-archivegroupid-closure-return-deviceaddress-map-closure-sig1)

## 相关实现
- 被调者：[CaptureResult.archiveGroupID.closure@return-deviceaddress-map](archivegroupid/closures/return-deviceaddress-map.md#sym-capture-captureresult-archivegroupid-closure-return-deviceaddress-map-closure-sig1)
