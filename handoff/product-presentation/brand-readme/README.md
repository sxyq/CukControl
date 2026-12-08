# BRAND-001/002 · 品牌、双语首页和展示验收

## 已交付（2026-12-09）

[main 1c018e05](https://github.com/sxyq/CukControl/commit/1c018e05ae5971cacb8d46f28deb58be9340e1e5)：双语 README；1600×700 浅/深色 SVG 头图；1280×640 社交预览 SVG；品牌维护说明。6文件，静态相对链接48/48有效，未改 Swift、应用图标或发行包。采用现有真实设备素材及 v0.3.0 截图；保留上游署名、MIT、签名限制、系统要求及本机数据说明。品牌文案“让每一瓦功率，都清晰可见。” / “Power, at your fingertips.”。

布局参考 MonitorControl、Ice、Stats、IINA、Maccy、Boring Notch；不是代码或图形上游。正式图片及维护规则见 [brand/README.md](https://github.com/sxyq/CukControl/blob/1c018e05ae5971cacb8d46f28deb58be9340e1e5/docs/assets/brand/README.md)。

## 待验收

- 在 GitHub 实际页面核查中英文、浅深色 picture、窄屏阅读、下载及图像显示；本轮没有真实网页渲染验收。
- 正式主页仍使用三张 v0.3.0 截图，其中充电模式截图明确标注为局部。可从 [历史隔离 UI 截图](../../macos-audit/screenshots/) 选择经典平面、3D、四模式和报告等候选；先确认具体源版本、模拟/真机身份、真实内容、脱敏与当前界面一致性，再决定是否移入 main。不能把模拟数据称为实机验收。
- 社交分享 SVG 已提交，PNG 在上一对话交付；GitHub Settings 中 Social preview 尚未有启用证据，不能声称已设置。需要实际 raster 上传及预览验收。
- 按用户授权在真实 macOS 生成新版本截图，不为截图擅自替换、启动正式应用或操作真实设备。

BRAND-001 已完成静态交付范围，BRAND-002 仍 REVIEW。交接更新不包含向 main 新增图片或修改仓库设置。
