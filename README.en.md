<p align="center"><a href="README.md">简体中文</a> · <b>English</b></p>

<h1 align="center"><img src="src/macos/Resources/AppIcon.png" alt="" width="52"> CukControl</h1>

<p align="center"><b>Power, at your fingertips.</b><br>
A native macOS utility for the CUKTECH 10 Ultra display model (AD1204U).</p>

<p align="center">
  <a href="https://github.com/sxyq/CukControl/releases/tag/macos-v0.3.1">Historical macOS v0.3.1</a> ·
  <a href="docs/README.md">Engineering documentation</a> ·
  <a href="LICENSE">MIT License</a>
</p>

Historical downloads: [DMG](https://github.com/sxyq/CukControl/releases/download/macos-v0.3.1/CukControl-0.3.1-mac.dmg) · [ZIP](https://github.com/sxyq/CukControl/releases/download/macos-v0.3.1/CukControl-0.3.1-mac.zip) · [macOS v0.3.1](https://github.com/sxyq/CukControl/releases/tag/macos-v0.3.1)

## Features

- View live power, voltage, current and connection state for all four USB ports.
- See port locations on the 3D charger; drag to rotate, double-click to reset, and interact with the physical prongs and screen touch key.
- Manage port power, charging modes and device settings over BLE; view live charts, output summaries and capture history.
- Native macOS window and title bar; monitoring, charging-mode selection and expanded preview share one model with continuous transitions.
- Chart power, voltage, current, Wh and mAh, or combine three plots with independent Y axes. Shared C3+A metering is counted once.

## Actual application screens

These repository screenshots show the historical macOS Universal Release 0.3.1. The currently installed app corresponds to source commit `3253972cb23539cf00e11a1f830435d78254e18f`; no new screenshots were captured in this task.

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-monitor.png" alt="CukControl running monitor window" width="620"></p>

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-mode.png" alt="CukControl running charging modes" width="620"></p>

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-preview.png" alt="CukControl running expanded 3D preview" width="620"></p>

## Current status and limitations

The application version remains 0.3.1. `macos-v0.3.1` is a historical release tag, not the current `main` worktree or installed source revision. Current `main` retains production source commit `3253972cb23539cf00e11a1f830435d78254e18f` and subsequent documentation and index records; the installed binary corresponds to that production commit. The old v0.3.1 DMG, ZIP and signing details are in the [historical release notes](docs/90-历史归档/发行说明/macOS/release-0.3.1.md). The locally installed app revision, signature, BLE state and process are recorded in the [build and runtime ledger](docs/20-源码实现/macOS/工程与测试.md).

Some prong recess and hinge dimensions are model estimates. Visual scale, rapid reversal behavior and correspondence to the physical device still require user acceptance on the current build. Precise factory references for some screen pages are unavailable. Thermal status follows protocol fields actually returned by the charger. Historical CPU, RSS and Physical Footprint samples were collected under different conditions and do not establish a cross-version performance gain.

A 60-second passive sample was taken from the `3253972` installation on macOS 27.3, an Apple Silicon 10-core/16-GiB Mac: six valid CPU intervals averaged 1.78%, with a 2.1% P95 and peak; 5–7 threads were observed. A later single point recorded RSS of 33,619,968 bytes and Physical Footprint of 31,425,520 bytes, with a sampled peak of 37,159,872 bytes. Startup logs recorded BLE authentication with firmware `2.1.2_0079`; window visibility, model activity, GPU, energy and temperature during sampling were unknown. See the [performance records](docs/30-性能/README.md).

## Build locally

Requires macOS 26 or later, the Swift 6.4 toolchain, and an Apple Silicon or Intel Mac. From the repository root:

```sh
bash scripts/macos/build_and_run.sh --verify --universal
```

The script builds a Universal Release, verifies its signature, installs to `/Applications/CukControl.app` and launches it. See the [development guide](docs/40-开发维护/README.md) for details.

## Documentation

- [Full documentation index](docs/README.md)
- [System architecture](docs/00-总览/工程架构.md)
- [Product requirements](docs/10-需求/产品需求索引.md)
- [Requirements-to-source map](docs/20-源码实现/需求与源码映射.md)
- [Source and function navigation](docs/20-源码实现/macOS/README.md)
- [Current prong, 3D transition and performance tasks](docs/20-源码实现/macOS/当前任务.md)
- [Performance records](docs/30-性能/README.md)
- [Protocol and control references](docs/20-源码实现/协议/)

## Origin and acknowledgements

The project originated from [Blank2007/cuktech-ultra-tray](https://github.com/Blank2007/cuktech-ultra-tray). Full attribution and license terms are in [NOTICE](NOTICE). This independent project is not affiliated with CUKTECH, Xiaomi or their related brands.
