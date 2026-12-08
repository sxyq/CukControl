# CukControlUpdater.swift

源码：<code>src/macos/Sources/CuktechTray/App/CukControlUpdater.swift</code>；源码版本 <code>5ce95d67116dd8ab943c62da124c6caaa9387a89</code>；244 行。13 个普通实现体、3 个闭包体。需求 R-12、R-14。
；CSV 实现体 22 条。

## 类型与属性

| 类型/属性 | 状态和数据流 |
|---|---|
| UpdateGate.shared/active | actor 单例；active 控制同进程单个更新流程。 |
| CukControlInstaller.destination | 固定 /Applications/CukControl.app。 |
| CukControlUpdater | 无实例字段；暂存、helper 交接、替换和回退均为静态流程。 |

## 普通实现体

<a id="sym-cukcontrolupdater-updategate-acquire-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#UpdateGate.acquire()#method#func acquire() -> Bool

完整签名：func acquire() -> Bool。起止行：L12–L16；访问级别：internal。
功能与设计目的：排除同进程重复更新。
输入参数：无。
返回值与错误：活动时 false；否则占用并 true；不抛错。
实现流程：读取 active；已占用则返回 false；否则置 true。
调用关系：直接调用者 CukControlUpdater.downloadAndInstall；无其他被调函数。
状态与副作用：改 actor 字段 active。
并发及生命周期：actor 隔离串行处理。
边界条件：单进程单个更新。
算法及性能：O(1)。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-updategate-release-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#UpdateGate.release()#method#func release()

完整签名：func release()。起止行：L18–L18；访问级别：internal。
功能与设计目的：释放更新占用。
输入参数：无。
返回值与错误：Void；不抛错。
实现流程：active=false。
调用关系：直接调用者 CukControlUpdater.downloadAndInstall 的 catch 分支；无被调函数。
状态与副作用：清除 actor 占用。
并发及生命周期：actor 隔离；成功流程由旧 App 退出。
边界条件：仅失败路径调用。
算法及性能：O(1)。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolinstaller-copycurrentapp-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlInstaller.copyCurrentApp()#method#static func copyCurrentApp() throws

完整签名：static func copyCurrentApp() throws。起止行：L24–L37；访问级别：internal。
功能与设计目的：把当前 app 安装到 /Applications/CukControl.app。
输入参数：无。
返回值与错误：Void；FileManager 的复制、替换、移动错误向上传递。
实现流程：标准化当前 bundle 路径；若已是目标则结束；创建同父目录随机临时 app；复制；目标存在则 replaceItemAt，否则 move；defer 清临时路径。
调用关系：直接调用者 TrayController.installApp；被调 FileManager.copyItem/replaceItemAt/moveItem/removeItem。
状态与副作用：替换或新建 /Applications/CukControl.app；不触碰 AppSettings.directory。
并发及生命周期：同步文件操作；临时 app 函数结束时清除。
边界条件：目标路径已是当前 bundle 时不复制。
算法及性能：O(app bundle 字节量) I/O；同一时刻一份临时 app。
需求及验证证据：R-12；无安装测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-downloadandinstall-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.downloadAndInstall(_:)#method#static func downloadAndInstall(_ release: UpdateChecker.Release) async throws

完整签名：static func downloadAndInstall(_ release: UpdateChecker.Release) async throws。起止行：L41–L49；访问级别：internal。
功能与设计目的：串行化并启动应用内更新。
输入参数：release 包含版本、资产地址与摘要。
返回值与错误：Void；无法占用时抛 NSError；下游错误原样抛出。
实现流程：await acquire；失败则抛错；调用 stageAndLaunch；catch 中 release 并 rethrow。
调用关系：直接调用者 AboutView.statusRow 安装 task、TrayController.offerUpdate task；被调 UpdateGate.acquire/release、stageAndLaunch。
状态与副作用：启动网络/文件更新流程，成功将请求旧 App 退出。
并发及生命周期：异步；actor gate 只限同进程更新。
边界条件：另一个更新已运行时拒绝本次。
算法及性能：协调 O(1)，其余由 stageAndLaunch。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.stageAndLaunch(_:)#method#private static func stageAndLaunch(_ release: UpdateChecker.Release) async throws

完整签名：private static func stageAndLaunch(_ release: UpdateChecker.Release) async throws。起止行：L51–L100；访问级别：private。
功能与设计目的：下载、验证并把安装任务交给 helper。
输入参数：release 版本、HTTPS zip URL、SHA-256 摘要。
返回值与错误：Void；URLSession、文件、子进程、bundle 和签名错误抛出。
实现流程：验证资产与摘要格式；在当前 bundle 同目录建随机 work；ephemeral URLSession 下载且设请求/资源超时；要求 HTTP 200；sha256 逐块读取并比对；ditto 解压；比对版本与 bundle id；verifyPublisher；用当前 executable 以 --apply-update 启 helper；标记 handedOff 并在主线程 terminate。
调用关系：直接调用者 downloadAndInstall；被调 sha256、run、verifyPublisher、CukControlApp helper 参数入口。
状态与副作用：网络下载、创建/删除暂存数据、启动子进程、请求退出。未交接时 defer 删除 work；URLSession 失效并移除 zip。
并发及生命周期：异步 URLSession；成功交接后 helper 接管 work。
边界条件：release 无 URL/digest、HTTP 非 200、摘要不符、版本或 bundle ID 不符均报错。
算法及性能：O(zip 字节量)；摘要读取块 1 MiB；暂存 zip 与展开 app。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-applystagedupdate-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.applyStagedUpdate(_:)#method#static func applyStagedUpdate(_ args: [String]) throws -> String?

完整签名：static func applyStagedUpdate(_ args: [String]) throws -> String?。起止行：L102–L160；访问级别：internal。
功能与设计目的：等待旧进程退出、切换 app bundle、启动新版并在失败时恢复旧包。
输入参数：5 个字符串依次代表 staged、target、current、PID、work。
返回值与错误：成功返回可选清理提示；路径/签名/进程/启动/回退错误抛出。
实现流程：验证参数、PID、current bundle 及路径关系；defer 删除 work；验证 staged bundle id 与签名；最多等旧进程 45 秒；旧目标移到随机 rollback app；staged 移到 target；/usr/bin/open 启新版；最多等 20 秒确认新进程与 URL；失败时移开失败版并恢复旧版；成功后删除 rollback，删除失败返回提示。
调用关系：直接调用者 CukControlApp.init 的 --apply-update 分支；被调 verifyPublisher、waitForExit、run、waitForLaunch。
状态与副作用：移动、替换、启动、删除 app bundle；回退路径失败时保留路径并报错。
并发及生命周期：helper 独立进程；退出前由 defer 清 work。
边界条件：只接受规定的 5 参数与同一父目录下 staged/target/current 关系。
算法及性能：O(bundle 字节量) 文件移动；有目标时暂留一份回退 app。
需求及验证证据：R-14；无更新测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-sha256-of-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.sha256(of:)#method#private static func sha256(of url: URL) throws -> String

完整签名：private static func sha256(of url: URL) throws -> String。起止行：L162–L168；访问级别：private。
功能与设计目的：计算下载 zip 的 SHA-256 摘要。
输入参数：文件 URL。
返回值与错误：小写十六进制 String；文件读取错误抛出。
实现流程：打开 FileHandle；每次读最多 1 MiB；更新 CryptoKit SHA256；输出十六进制并 defer 关闭。
调用关系：直接调用者 stageAndLaunch；被调 FileHandle、CryptoKit.SHA256、map 闭包。
状态与副作用：顺序读取文件。
并发及生命周期：同步执行于异步 stageAndLaunch 所在任务；句柄函数结束关闭。
边界条件：空文件得到空输入摘要；读取异常抛出。
算法及性能：O(file size) 时间，1 MiB 最大读取块。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-verifypublisher-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.verifyPublisher(_:)#method#private static func verifyPublisher(_ staged: URL) throws

完整签名：private static func verifyPublisher(_ staged: URL) throws。起止行：L170–L181；访问级别：private。
功能与设计目的：比较候选 app 与当前 app 的签名身份。
输入参数：候选 bundle URL。
返回值与错误：Void；bundle id、签名读取/有效性/team 不符均抛 NSError。
实现流程：读当前 bundle id；对当前与候选调用 signingInfo；要求两 identifier 等于 bundle id 且 team 相同。
调用关系：直接调用者 stageAndLaunch、applyStagedUpdate；被调 signingInfo。
状态与副作用：只读签名元数据。
并发及生命周期：同步 Security API 调用。
边界条件：team 为 Optional，源码要求两侧相等。
算法及性能：两次签名元数据读取，随 bundle 签名大小变化。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-signinginfo-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.signingInfo(_:)#method#private static func signingInfo(_ url: URL) throws -> (identifier: String, team: String?)

完整签名：private static func signingInfo(_ url: URL) throws -> (identifier: String, team: String?)。起止行：L183–L196；访问级别：private。
功能与设计目的：读取静态代码签名标识和 team。
输入参数：app bundle URL。
返回值与错误：二元组；Security status 非成功、字典字段缺失均抛 NSError。
实现流程：SecStaticCodeCreateWithPath；SecStaticCodeCheckValidity；SecCodeCopySigningInformation；读取 identifier/team。
调用关系：直接调用者 verifyPublisher；被调 Security.framework SecStaticCode API。
状态与副作用：只读签名信息。
并发及生命周期：同步。
边界条件：identifier 必须存在；team 可为空。
算法及性能：由系统签名检查决定。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-waitforexit-timeout-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.waitForExit(_:timeout:)#method#private static func waitForExit(_ pid: pid_t, timeout: TimeInterval) throws

完整签名：private static func waitForExit(_ pid: pid_t, timeout: TimeInterval) throws。起止行：L198–L206；访问级别：private。
功能与设计目的：等待指定旧 App 进程退出。
输入参数：PID 与秒数上限。
返回值与错误：退出/身份不匹配时 Void；超时抛 NSError。
实现流程：比较 systemUptime deadline；按 PID 读取 NSRunningApplication；仅同 bundle id 时继续；每 0.1 秒 sleep。
调用关系：直接调用者 applyStagedUpdate；被调 NSRunningApplication、Thread.sleep。
状态与副作用：阻塞 helper 调用线程。
并发及生命周期：同步轮询至上限。
边界条件：PID 不存在或不是当前 bundle 即返回。
算法及性能：最多 timeout/0.1 次查询。
需求及验证证据：R-14；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-waitforlaunch-bundleid-excluding-timeout-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.waitForLaunch(_:bundleID:excluding:timeout:)#method#private static func waitForLaunch(_ target: URL, bundleID: String, excluding pid: pid_t, timeout: TimeInterval) throws

完整签名：private static func waitForLaunch(_ target: URL, bundleID: String, excluding pid: pid_t, timeout: TimeInterval) throws。起止行：L208–L219；访问级别：private。
功能与设计目的：确认替换后的 app 已以目标路径启动。
输入参数：target、bundleID、排除 PID、超时。
返回值与错误：找到不同 PID 且标准化 bundleURL 等于 target 即返回；超时抛错。
实现流程：每 0.1 秒枚举同 bundleID 的运行应用并匹配目标。
调用关系：直接调用者 applyStagedUpdate；被调 NSRunningApplication.runningApplications、where 闭包。
状态与副作用：阻塞 helper 线程。
并发及生命周期：轮询至超时。
边界条件：不把 helper 自身当新版进程。
算法及性能：每轮 O(同 bundle 进程数)。
需求及验证证据：R-14；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-run-timeout-operation-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.run(_:timeout:operation:)#method#private static func run(_ process: Process, timeout: TimeInterval, operation: String) throws

完整签名：private static func run(_ process: Process, timeout: TimeInterval, operation: String) throws。起止行：L221–L238；访问级别：private。
功能与设计目的：有时限地运行 ditto/open 系统子进程。
输入参数：Process、时间上限、错误操作名。
返回值与错误：零退出码返回；启动失败、超时或非零码抛错。
实现流程：run；每 0.1 秒轮询；超时 terminate，等 1 秒后仍运行则 SIGKILL；等待退出并检查 terminationStatus。
调用关系：直接调用者 stageAndLaunch、applyStagedUpdate；被调 Process.run/terminate/waitUntilExit 与 Darwin.kill。
状态与副作用：启动/终止子进程。
并发及生命周期：同步阻塞 helper/main task 的当前线程。
边界条件：杀进程仅在 terminate 后仍运行时发生。
算法及性能：最多 timeout 加 1 秒收尾。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-failure-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.failure(_:)#method#private static func failure(_ message: String) -> NSError

完整签名：private static func failure(_ message: String) -> NSError。起止行：L240–L242；访问级别：private。
功能与设计目的：统一构造更新错误。
输入参数：localized description。
返回值与错误：NSError(domain: CukControlUpdater, code: 1)。
实现流程：将 message 放入 NSLocalizedDescriptionKey。
调用关系：直接调用者本文件其他更新方法；被调 NSError initializer。
状态与副作用：无。
并发及生命周期：同步。
边界条件：message 原样传递。
算法及性能：O(1)。
需求及验证证据：R-14；未验证：本轮未执行测试或构建。

## 闭包实现体

<a id="sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-closure-await-mainactor-run-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.stageAndLaunch(_:).closure@await-mainactor-run#closure#closure()#callsite#await MainActor.run
完整签名：closure()。起止行：L99–L99；访问级别：词法闭包。
父实现体：stageAndLaunch；语法位置 L99 MainActor.run；触发：helper 成功启动且 handedOff 已置 true；捕获：无；输入输出：无/Void；状态变化：请求 NSApp 退出。
功能与设计目的：在主线程终止旧 app。输入参数：无。返回值与错误：Void。实现流程：NSApp.terminate(nil)。调用关系：stageAndLaunch 创建；被调 NSApp.terminate。状态与副作用：启动退出流程。并发及生命周期：MainActor 同步闭包。边界条件：仅交接后运行。算法及性能：O(1)。需求及验证证据：R-14；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-sha256-of-closure-return-hash-finalize-map-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.sha256(of:).closure@return-hash-finalize-map#closure#closure($0)#callsite#return hash.finalize().map
完整签名：closure($0)。起止行：L167–L167；访问级别：词法闭包。
父实现体：sha256；语法位置 L167 finalize().map；触发：SHA256 finalize 后逐字节；捕获：无；输入输出：UInt8→两位小写十六进制 String；状态变化：无。
功能与设计目的：编码摘要字节。输入参数：一个 digest byte。返回值与错误：两字符 String。实现流程：String(format: "%02x", byte)。调用关系：map 回调；被调 Foundation String(format:).状态与副作用：无。并发及生命周期：同步。边界条件：UInt8 固定范围。算法及性能：常量时间/字节。需求及验证证据：R-14；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-waitforlaunch-bundleid-excluding-timeout-closure-contains-where-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.waitForLaunch(_:bundleID:excluding:timeout:).closure@contains-where#closure#closure($0)#callsite#.contains(where:
完整签名：closure($0)。起止行：L213–L215；访问级别：词法闭包。
父实现体：waitForLaunch；语法位置 L213–215 contains(where:)；触发：每轮遍历运行进程；捕获：bundleID、excluding pid、target；输入输出：NSRunningApplication→Bool；状态变化：无。
功能与设计目的：匹配新 app 进程。输入参数：候选运行 app。返回值与错误：bundle id 相同、pid 不同且 bundleURL 等于 target 时 true。实现流程：三条件与运算。调用关系：where 谓词由 waitForLaunch 调用；读取 NSRunningApplication 属性。状态与副作用：只读。并发及生命周期：同步谓词。边界条件：忽略 helper PID。算法及性能：O(1) 每进程。需求及验证证据：R-14；未验证：本轮未执行测试或构建。

## CSV 中的其余实现体

<a id="sym-cukcontrolupdater-cukcontrolinstaller-copycurrentapp-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlInstaller.copyCurrentApp().$defer#nested_function#defer
完整签名：defer。起止行：L29–L29；访问级别：词法 defer 清理块。
父实现体 Symbol_ID：未知：当前索引无父实现体 ID；语法位置：L29 的 defer 清理体。
功能与设计目的：清理暂存应用包。
输入参数：局部 URL staged。
返回值与错误：无返回值；try? 忽略删除错误。
实现流程：调用 FileManager.default.removeItem(at: staged)。
调用关系：直接调用者 未知：当前索引无父实现体 ID；被调 Foundation FileManager.default.removeItem(at:)。
状态与副作用：尝试删除暂存路径，不写用户配置。
并发及生命周期：同步 defer；copyCurrentApp() 的所有已注册退出路径执行。
边界条件：源等于目标会在 defer 注册前返回；移动/替换后 staged 已不存在时删除错误被忽略。
算法及性能：一次文件系统删除调用；目录树耗时未测量。
需求及验证证据：R-12（父流程）；未找到该清理体的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.stageAndLaunch(_:).$defer#nested_function#defer
完整签名：defer。起止行：L64–L64；访问级别：词法 defer 清理块。
父实现体 Symbol_ID：未知：当前索引无父实现体 ID；语法位置：L64 的 defer 清理体。
功能与设计目的：未交接 helper 时清理更新工作目录。
输入参数：manager、work、可变 handedOff。
返回值与错误：无返回值；try? 忽略删除错误。
实现流程：仅当 handedOff 为 false 时删除 work。
调用关系：直接调用者 未知：当前索引无父实现体 ID；被调 Foundation FileManager.removeItem(at:)。
状态与副作用：交接前异常/返回时尝试删除目录；helper 启动成功后保留给 helper 使用。
并发及生命周期：同步 defer；stageAndLaunch(_:) 退出时读取最终标志。
边界条件：helper.run() 成功后标志置 true；此前异常路径才清理。
算法及性能：一次条件判断与目录删除调用；目录大小及耗时未测量。
需求及验证证据：R-14（父流程）；未找到该清理体的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-defer-nested-function-sig2"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.stageAndLaunch(_:).$defer#nested_function#defer#occurrence#2
完整签名：defer。起止行：L70–L70；访问级别：词法 defer 清理块。
父实现体 Symbol_ID：未知：当前索引无父实现体 ID；语法位置：L70 的 defer 清理体。
功能与设计目的：结束下载请求会话。
输入参数：局部 URLSession session。
返回值与错误：无返回值；invalidateAndCancel() 不抛错。
实现流程：调用 URLSession.invalidateAndCancel()。
调用关系：直接调用者 未知：当前索引无父实现体 ID；被调 Foundation URLSession.invalidateAndCancel()。
状态与副作用：取消未完成任务并使会话失效。
并发及生命周期：同步 defer；函数正常返回或抛错均执行。
边界条件：URLSession 创建后才注册；仅覆盖其后的请求路径。
算法及性能：一次 URLSession 调用；实际取消耗时未测量。
需求及验证证据：R-14（父流程）；未找到该清理体的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-defer-nested-function-sig3"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.stageAndLaunch(_:).$defer#nested_function#defer#occurrence#3
完整签名：defer。起止行：L74–L74；访问级别：词法 defer 清理块。
父实现体 Symbol_ID：未知：当前索引无父实现体 ID；语法位置：L74 的 defer 清理体。
功能与设计目的：移除已下载的临时 zip 文件。
输入参数：manager、zip URL。
返回值与错误：无返回值；try? 忽略删除错误。
实现流程：调用 manager.removeItem(at: zip)。
调用关系：直接调用者 未知：当前索引无父实现体 ID；被调 Foundation FileManager.removeItem(at:)。
状态与副作用：尝试删除 URLSession 下载文件。
并发及生命周期：同步 defer；下载返回 zip 后注册，函数退出时执行。
边界条件：下载抛错时未注册；此后 HTTP、摘要、解压或签名失败仍执行。
算法及性能：一次文件删除调用；文件大小及耗时未测量。
需求及验证证据：R-14（父流程）；未找到该清理体的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-applystagedupdate-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.applyStagedUpdate(_:).$defer#nested_function#defer
完整签名：defer。起止行：L120–L120；访问级别：词法 defer 清理块。
父实现体 Symbol_ID：未知：当前索引无父实现体 ID；语法位置：L120 的 defer 清理体。
功能与设计目的：清理 staged update 工作目录。
输入参数：manager、work URL。
返回值与错误：无返回值；try? 忽略删除错误。
实现流程：调用 manager.removeItem(at: work)。
调用关系：直接调用者 未知：当前索引无父实现体 ID；被调 Foundation FileManager.removeItem(at:)。
状态与副作用：尝试删除工作目录及剩余内容。
并发及生命周期：同步 defer；注册点之后所有返回/抛错路径执行。
边界条件：路径参数校验失败时尚未注册；目录删除错误不替代父方法结果。
算法及性能：一次目录树删除调用；剩余数据量及耗时未测量。
需求及验证证据：R-14（父流程）；未找到该清理体的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolupdater-cukcontrolupdater-sha256-of-defer-nested-function-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.sha256(of:).$defer#nested_function#defer
完整签名：defer。起止行：L164–L164；访问级别：词法 defer 清理块。
父实现体 Symbol_ID：未知：当前索引无父实现体 ID；语法位置：L164 的 defer 清理体。
功能与设计目的：关闭摘要读取文件句柄。
输入参数：局部 FileHandle file。
返回值与错误：无返回值；try? 忽略关闭错误。
实现流程：调用 file.close()。
调用关系：直接调用者 未知：当前索引无父实现体 ID；被调 Foundation FileHandle.close()。
状态与副作用：释放当前文件句柄。
并发及生命周期：同步 defer；FileHandle 创建后，sha256 正常返回或抛错时执行。
边界条件：FileHandle 初始化失败时未注册；关闭错误不替代读取/摘要错误。
算法及性能：一次关闭调用；耗时未测量。
需求及验证证据：R-14（父流程）；未找到该清理体的直接测试；未验证：本轮未执行测试或构建。

