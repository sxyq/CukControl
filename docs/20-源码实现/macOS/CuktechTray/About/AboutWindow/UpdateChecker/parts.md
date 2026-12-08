<a id="sym-aboutwindow-updatechecker-parts-method-sig1"></a>
# `UpdateChecker.parts(_:)`

**签名：** `private static func parts(_ v: String) -> [Int]`<br>
**源码：** [AboutWindow.swift:121–123](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L121-L123)

**职责：** 解析版本比较所需的整数数组。
**结果：** 返回段数组；无法转换的段取 0。
**边界：** 没有前导数字时该段为 0。

```mermaid
flowchart TD
    N0["按点切分"]
    N1["提取每段前导数字"]
    N2["转 Int"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [v-split-separator-map](parts/closures/v-split-separator-map.md#sym-aboutwindow-updatechecker-parts-closure-v-split-separator-map-closure-sig1)

## 相关实现
- 调用者：[UpdateChecker.isNewer(_:than:)](isnewer-than.md#sym-aboutwindow-updatechecker-isnewer-than-method-sig1)
- 被调者：[UpdateChecker.parts(_:).closure@v-split-separator-map](parts/closures/v-split-separator-map.md#sym-aboutwindow-updatechecker-parts-closure-v-split-separator-map-closure-sig1)
