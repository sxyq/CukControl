# MAC-012 性能与资源量测（尚未执行）

历史静态审计认为以下设计应保留：BLE 命令串行、采集样本上限、历史长度限制、3D 按需绘制、不可见时停止绘制、文字变化才更新纹理、最近点二分查找（前提样本有序）、删除重复统计及受控归档。不存在本轮真实 CPU、内存、GPU、延迟数字或优化比例。

| 热点 | 待验证现象 |
|---|---|
| PowerChartView.init | 全指标曲线初始化、重复统计 |
| CaptureTraceView.init / CapturePortReportView.makePort | 累计、拼接、裁切、排序和选区计算 |
| DashboardView | 历史记录分组/排序 |
| PanelView.loadCaptures | 逐个 gzip 进程、全量历史读取 |
| ClassicDeviceView.screenImage / ChargerSceneView | 图像/纹理生成、隐藏窗口 GPU 及异常资源 |
| NotifyQueue / BleScanner | 队列搬移、增长和反复排序 |
| XiaomiClient.devices | 串行网络请求及取消 |
| TrayController.installApp | 主线程同步复制 |
| ClockSchedule.arm | 失败后高频唤醒 |

量测方案：同设备、同源 SHA、相同轮询/采样区间、真实运行条件下，分别记录窗口关闭、菜单栏、独立窗口、3D、平面、图表滚动/悬停、长时间采集、归档加载及设备重连。记录系统/架构、CPU、内存增长、主线程阻塞、帧/GPU、I/O、采样时间和测量工具，保留脱敏原始证据。先正确性，再性能；优化前后执行同样条件和回归，不改变采样、积分或功能语义来制造性能收益。性能结论不得只靠源码推测。
