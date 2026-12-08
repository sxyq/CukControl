<a id="sym-aboutwindow-updatechecker-macversion-inassetname-method-sig1"></a>
# `UpdateChecker.macVersion(inAssetName:)`

**签名：** `static func macVersion(inAssetName name: String) -> String?`<br>
**源码：** [AboutWindow.swift:102–108](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L102-L108)

**职责：** 从 zip 资产名提取三段 macOS 版本。
**结果：** 格式不符返回 nil；不抛错。
**边界：** 空段、非数字、段数不为 3 均返回 nil。

```mermaid
flowchart TD
    N0["匹配 CukControl- 与 -mac.zip"]
    N1["切取中间段"]
    N2["要求 3 段且每段为十进制数字"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [return-parts-count-3-parts-allsatisfy](macversion-inassetname/closures/return-parts-count-3-parts-allsatisfy.md#sym-aboutwindow-updatechecker-macversion-inassetname-closure-return-parts-count-3-parts-allsatisfy-closure-sig1)

## 相关实现
- 调用者：[UpdateChecker.fetchLatestMacRelease()](fetchlatestmacrelease.md#sym-aboutwindow-updatechecker-fetchlatestmacrelease-method-sig1)
- 被调者：[UpdateChecker.macVersion(inAssetName:).closure@return-parts-count-3-parts-allsatisfy](macversion-inassetname/closures/return-parts-count-3-parts-allsatisfy.md#sym-aboutwindow-updatechecker-macversion-inassetname-closure-return-parts-count-3-parts-allsatisfy-closure-sig1)
