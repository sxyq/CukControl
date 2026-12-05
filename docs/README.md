# 文档索引

## 产品定义与实现对应

| 顺序 | 文档 | 内容 |
|---|---|---|
| 1 | [系统架构](architecture/system-overview.md) | 数据流、模块边界、源码目录与本机数据位置 |
| 2 | [产品需求](requirements/product-requirements.md) | 17 项用户行为及 macOS / Windows 实现状态 |
| 3 | [需求—源码—函数映射](implementation/requirements-to-code.md) | 每项需求对应的实际文件与函数；Windows 采集存储差异单列 |
| 4 | [macOS 函数索引](implementation/macos-function-index.csv) | CodeGraph 定位 Swift 函数/方法，并从源码记录签名与行号；仅唯一对应的函数标注需求编号。首次运行 `codegraph init -y .`，后续运行 `codegraph sync . && python3 tools/function_index.py` |

使用说明：[Windows](../README.md) · [macOS](../mac/README.md)。

## 协议依据

- [米家、BLE 与 MIoT 调研](protocol/protocol-research.md)
- [端口控制、模式与设备设置实测](protocol/control-protocol.md)

## 平台工程与历史

- `windows/engineering/`：Windows 界面和任务栏工程记录。
- `windows/history/`、`windows/research/`：旧方案与技术调研；不作为当前实现入口。
- `macos/history/`：早期 Mac 方案记录；当前结构见系统架构页。
- `releases/windows/`：历史发行说明。

## 媒体与其他材料

- `media/windows/`、`media/macos/`：README 与平台文档使用的截图。
- `marketing/`：Coolapk 介绍稿。
- `../mac/Tests/`：已有 SwiftPM 测试源码。
- `../tools/`：黄金向量、旧登录工具和 Windows 开发诊断，不随应用运行。
