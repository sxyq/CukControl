<p align="center"><a href="README.md">简体中文</a> · <b>English</b></p>

<h1 align="center"><img src="src/macos/Resources/AppIcon.png" alt="" width="52"> CukControl</h1>

<p align="center"><b>Live monitoring and charging control, native to your Mac.</b><br>
For the CUKTECH 10 Ultra display model (AD1204U).</p>

<p align="center">
  <a href="https://github.com/sxyq/CukControl/releases/latest"><img src="https://img.shields.io/github/v/release/sxyq/CukControl?style=flat-square" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/macOS-26%2B-43536b?style=flat-square" alt="macOS 26+">
  <img src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2B%20Intel-43536b?style=flat-square" alt="Universal: Apple Silicon and Intel">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-43536b?style=flat-square" alt="MIT license"></a>
</p>

<p align="center">
  <a href="https://github.com/sxyq/CukControl/releases/download/macos-v0.3.1/CukControl-0.3.1-mac.dmg"><img src="https://img.shields.io/badge/Download%20for%20Mac-DMG-2169d4?style=for-the-badge&logo=apple&logoColor=white" alt="Download for Mac (DMG)"></a>
</p>

<p align="center"><a href="https://github.com/sxyq/CukControl/releases/download/macos-v0.3.1/CukControl-0.3.1-mac.zip">ZIP package</a> · <a href="https://github.com/sxyq/CukControl/releases/latest">Latest release</a> · <a href="docs/README.md">Developer docs</a> · <a href="https://github.com/sxyq/CukControl/issues">Feedback</a></p>

<p align="center"><sub>macOS 0.3.1 · Source tag macos-v0.3.1 · Free and open source · Independent third-party app</sub></p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/brand/hero-dark.svg">
    <img src="docs/assets/brand/hero-light.svg" alt="CukControl — Power, at your fingertips." width="920">
  </picture>
</p>

---

## Features at a glance

| Live monitoring | Charging control | Capture & analysis |
| --- | --- | --- |
| See power, voltage, current and device status across four ports, mapped to a 3D charger. | Control port power, charging modes, display and fast-charge protocols over Bluetooth, and schedule shutdowns locally. | Explore live charts, capture reports and per-second readings; export CSV when needed. |

### Live monitoring — every port at a glance

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-monitor.png" alt="CukControl v0.3.1 running monitor with a 3D charger and four-port readings" width="620"></p>
<p align="center"><sub>Locally installed Universal Release build · CUKTECH 10 Ultra firmware 2.1.2_0079 · actual device readings at capture time</sub></p>

Charging mode selection and expanded preview share the same 3D device instance. The model retains its original physical size while the port cards, details and chart transition around it.

### Charging modes — manage output from your Mac

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-mode.png" alt="CukControl v0.3.1 charging mode page running on macOS" width="620"></p>
<p align="center"><sub>Locally installed Release build · four charging modes</sub></p>

### 3D preview — rotation and physical controls

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-preview.png" alt="CukControl v0.3.1 expanded 3D charger preview running on macOS" width="620"></p>
<p align="center"><sub>Locally installed Release build · expanded 3D device preview</sub></p>

### Live charts — see how output changes over time

View power, voltage, current, Wh, mAh, or three combined plots with a shared time cursor. Power, voltage and current have independent Y axes. Chart filters work independently of the selected model port, and missing readings remain gaps. Drag the model to rotate, double-click to restore its pose, or click a recess or prong to fold or unfold both prongs.

Also includes a classic flat device view, multiple-device management, menu bar controls, local schedules, capture history and export. See the [macOS usage and feature guide](src/macos/README.md) for details and limitations.

> C3 and A share a power meter and appear as C3+A; their output is counted once.

## Download and install

| Item | Requirement |
| --- | --- |
| System | macOS 26 or later |
| Processor | Apple Silicon or Intel (Universal) |
| Charger | CUKTECH 10 Ultra display model AD1204U |
| Connection | Bluetooth Low Energy |

1. Download the DMG or ZIP from [Releases](https://github.com/sxyq/CukControl/releases/latest).
2. Open the DMG and drag `CukControl.app` into Applications; for ZIP, extract and move the app.
3. Open CukControl and grant Bluetooth access when prompted.

> [!NOTE]
> Packages are signed with the local `FrsetDev` certificate. Apple Developer ID notarization is unavailable. Follow macOS security prompts on first launch. A SHA-256 file is included on the download page.

## Pair for the first time

1. Power on the charger and bind it in the Mi Home app on your phone.
2. Open **Discover & Pair** in CukControl and choose **Pair with Mi Home QR code**.
3. Confirm the login on your phone, then select the charger from the list.
4. Live readings appear after Bluetooth authentication completes.

If you already have device credentials, choose **Enter credentials manually** and provide the Bluetooth address and 24-character hexadecimal TokenHex. The first QR login contacts Xiaomi Cloud; readings and controls after pairing use the local Bluetooth connection.

## Local operation and privacy

Live history records per-port polls, notifications and observed missing-data boundaries. Each port retains up to 1,800 seconds or 7,200 events, whichever limit is reached first; the chart reports the actual span. Real zero readings remain visible, while stale readings do not create samples. Live chart data stays in memory; completed captures are saved locally, and CSV is created when you export it.

Live charts initially show all ports. Select C1, C2, C3 or A to filter the chart, or All to restore every port. Monitoring, charging modes and preview share a continuous device-view layout transition and follow the macOS Reduce Motion setting.

Short passive samples on macOS 27.2.1, Apple M5, Universal 0.3.1, with BLE connected in the same process. Each CPU group contains 31 valid intervals spanning 35 and 34 seconds respectively.

| State | CPU mean / P95 / peak | RSS | Physical Footprint |
| --- | --- | --- | --- |
| Window closed | 0.64% / 1.1% / 1.2% | 12.66–17.86 MiB | 264 MB |
| Monitor reopened and idle | 4.09% / 6.2% / 7.1% | 52.36–56.17 MiB | 334–343 MB |

RSS comes from `ps`. Physical Footprint comes from `footprint` and retains its native MB unit. GPU frame rate and energy are unknown. Raw data, threads, process-lifetime memory peaks and conditions are in the [runtime record](docs/20-源码实现/macOS/工程与测试.md).

Recess and hinge details remain model estimates. Rapid animation reversal and final visuals await user acceptance. Intel hardware execution and some graphics-memory attribution remain unmeasured. Thermal information follows fields actually reported by the protocol, and precise factory references are still missing for some screen pages. See the [known items](docs/90-历史归档/发行说明/macOS/release-0.3.1.md#实际限制与待验收项目).

App data lives in `~/Library/Application Support/CuktechTray/`, including device settings, the Mi Home session, logs and captures. Mi Home handles your account password. CukControl does not upload device readings, settings or capture records. First-time QR pairing, update checks and user-initiated downloads contact their respective services.

<details>
<summary>Historical v0.3.0 local run snapshot</summary>

The previous README recorded a single macOS 27.2.1 arm64 run after about 48 minutes, with resident memory around 27.1 MiB, instantaneous CPU of 0.1%, and an installed app bundle of 7.2 MB.

</details>

## Development and documentation

CukControl uses SwiftUI, AppKit, Swift Charts and CoreBluetooth. The repository contains the macOS project; core logic, Bluetooth and UI are separate targets.

| Documentation | Contents |
| --- | --- |
| [macOS source and usage guide](src/macos/README.md) | Development, operation and detailed features |
| [System architecture](docs/00-总览/工程架构.md) | Layers, modules and project layout |
| [Product requirements](docs/10-需求/产品需求索引.md) | Requirements and acceptance conditions |
| [Requirements-to-source map](docs/20-源码实现/需求与源码映射.md) | Traceability from features to code |
| [Source and function navigation](docs/20-源码实现/macOS/README.md) | File, type and implementation reference |
| [Dashboard, interactions and 3D dimensions](docs/20-源码实现/macOS/CuktechTray/Dashboard/README.md) | Mode/preview transitions and geometry sources |
| [Build, tests and release](docs/20-源码实现/macOS/工程与测试.md) | SwiftPM, signing, measurements and limitations |
| [Documentation index](docs/README.md) | Full engineering documentation |

<details>
<summary>Build and test from source</summary>

From the repository root (the script builds, installs and launches the app):

```sh
./scripts/macos/build_and_run.sh
```

Run Swift Package tests:

```sh
swift test --package-path src/macos
```

Targets under `src/macos/Sources/`: `CuktechCore` (account, protocol and capture), `CuktechBle` (Bluetooth sessions), and `CuktechTray` (application and UI). Resources are under `src/macos/Resources/`, scripts under `scripts/macos/`, and tests under `src/macos/Tests/`.

</details>

## Upstream and acknowledgements

CukControl's code originated from [Blank2007/cuktech-ultra-tray](https://github.com/Blank2007/cuktech-ultra-tray); attribution and its MIT license are recorded in [NOTICE](NOTICE). That project is the upstream BLE charger-control tool. CukControl carries the project lineage into a native macOS app. This repository contains only the CukControl macOS project, not the upstream Windows source or build artifacts.

The following projects informed protocol research or interface decisions; their source is not distributed as part of this repository. See [NOTICE](NOTICE) for attribution details:

- [kairui1108/cuktech-ble-ha](https://github.com/kairui1108/cuktech-ble-ha): a BLE integration for using the charger with Home Assistant; consulted for protocol and control behavior.
- [kairui1108/cuktech-ble-esp32](https://github.com/kairui1108/cuktech-ble-esp32): an ESP32 bridge between the charger and Home Assistant; a reference for BLE bridging.
- [a1287448852/CuktechMac10Ultra](https://github.com/a1287448852/CuktechMac10Ultra): a native macOS menu bar app; a reference for interface organization and app lifecycle.
- [rytilahti/python-miio](https://github.com/rytilahti/python-miio): a Python library and command-line tool for Xiaomi smart appliances, consulted during MIoT protocol research.
- [iStat Menus](https://bjango.com/mac/istatmenus/) and [Stats](https://github.com/exelban/stats): references for menu bar information density and interaction, not code upstreams.


## License

Licensed under the [MIT License](LICENSE). CukControl is an independent third-party app, not affiliated with CUKTECH, Xiaomi or their related brands. See [NOTICE](NOTICE) for attribution and license details.
