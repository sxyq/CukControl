# `LogFile`

源码：[LogFile.swift:3–142](../../../../../../../src/macos/Sources/CuktechCore/App/LogFile.swift#L3-L142)

## 属性
- `url`
- `queue`
- `timestampFormatter`
- `maximumFileBytes`
- `retryStates`
- `reportedCapacityPaths`

## 嵌套类型
- [RetryState](RetryState/README.md)

## 实现入口
- [init(url:)](init-url.md#sym-logfile-logfile-init-url-initializer-sig1)
- [write(_:)](write.md#sym-logfile-logfile-write-method-sig1)
- [flush()](flush.md#sym-logfile-logfile-flush-method-sig1)
- [append(_:)](append.md#sym-logfile-logfile-append-method-sig1)
- [writeWithinLimit(_:)](writewithinlimit.md#sym-logfile-logfile-writewithinlimit-method-sig1)
- [fileSize(_:)](filesize.md#sym-logfile-logfile-filesize-method-sig1)
- [compress(_:to:)](compress-to.md#sym-logfile-logfile-compress-to-method-sig1)
- [recordCompressionFailure(for:at:)](recordcompressionfailure-for-at.md#sym-logfile-logfile-recordcompressionfailure-for-at-method-sig1)
