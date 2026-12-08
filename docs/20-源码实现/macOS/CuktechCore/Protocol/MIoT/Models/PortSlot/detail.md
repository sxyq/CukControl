<a id="sym-models-portslot-detail-getter-sig1"></a>
# `PortSlot.detail`

**签名：** `public var detail: String { get }`<br>
**源码：** [Models.swift:100–105](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L100-L105)

**职责：** 生成端口副标题。
**结果：** 按状态返回断电、无应答、空载或 V·A 文本。；CSV 返回语义：Void (implicit)

**流程：** 按 enabled、hasData、idle 顺序分支，最后格式化 V/A。
**状态 / 副作用：** 分配字符串。
**边界：** 优先级为断电 > 无应答 > 空载 > 读数。
