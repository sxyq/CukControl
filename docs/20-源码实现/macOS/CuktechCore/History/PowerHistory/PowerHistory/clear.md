<a id="sym-powerhistory-powerhistory-clear-method-sig1"></a>
# `PowerHistory.clear()`

**签名：** `public mutating func clear()`<br>
**源码：** [PowerHistory.swift:90–96](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L90-L96)

**职责：** 清空点并重置状态。
**状态 / 副作用：** mutating 修改所有历史状态。
**边界：** 保留容量。

```mermaid
flowchart TD
    N0["保留数组容量清理"]
    N1["firstPoint=0"]
    N2["lastT 负无穷"]
    N3["重置四口 lastReadAt"]
    N4["更换 revision"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[PowerHistory.add(_:at:maximumGap:)](add-at-maximumgap.md#sym-powerhistory-powerhistory-add-at-maximumgap-method-sig1)

**测试：** [testClockGoingBackwardsClears · PowerHistoryTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift)
