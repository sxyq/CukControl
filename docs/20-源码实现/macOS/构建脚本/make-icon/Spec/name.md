<a id="sym-make-icon-spec-name-getter-sig1"></a>
# `Spec.name`

**签名：** `var name: String { get }`<br>
**源码：** [make-icon.swift:21–23](../../../../../../scripts/macos/make-icon.swift#L21-L23)

**职责：** 由点数和倍率形成 iconset 文件名；倍率为 1 时使用 `icon_NxN.png`，倍率为 2 时使用 `icon_NxN@2x.png`。
**结果：** Void (implicit)
