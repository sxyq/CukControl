<a id="sym-powerhistory-powerhistory-demo-c3only-samples-now-unit-nested-function-sig1"></a>
# `PowerHistory.demo(c3Only:samples:now:).unit()`

**签名：** `func unit() -> Double`<br>
**源码：** [PowerHistory.swift:252–257](../../../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L252-L257)

**职责：** 推进 xorshift64 并产出千分位扰动。
**结果：** 按 13/7/17 位移 XOR；取 seed%1000 再除 1000。
**状态 / 副作用：** 捕获并更新 seed。
**边界：** O(1)，每次可复现。
