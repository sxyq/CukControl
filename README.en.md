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
  <a href="https://github.com/sxyq/CukControl/releases/download/v0.3.0/CukControl-0.3.0-mac.dmg"><img src="https://img.shields.io/badge/Download%20for%20Mac-DMG-2169d4?style=for-the-badge&logo=apple&logoColor=white" alt="Download for Mac (DMG)"></a>
</p>

<p align="center"><a href="https://github.com/sxyq/CukControl/releases/download/v0.3.0/CukControl-0.3.0-mac.zip">ZIP package</a> · <a href="https://github.com/sxyq/CukControl/releases/latest">Latest release</a> · <a href="docs/README.md">Developer docs</a> · <a href="https://github.com/sxyq/CukControl/issues">Feedback</a></p>

<p align="center"><sub>Current pictured release: v0.3.0 · Free and open source · Independent third-party app</sub></p>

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

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-v0.3.0-monitor-3d.png" alt="v0.3.0 monitoring view with the 3D charger and live four-port readings" width="620"></p>
<p align="center"><sub>Actual v0.3.0 screenshot · C1, C2, C3 and A</sub></p>

### Live charts — see how output changes over time

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-v0.3.0-live-chart.png" alt="v0.3.0 live power chart" width="620"></p>
<p align="center"><sub>Power, voltage, current, Wh and mAh · gaps represent missing readings</sub></p>

### Charging modes — manage output from your Mac

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-v0.3.0-mode.png" alt="Partial v0.3.0 charging mode view" width="620"></p>
<p align="center"><sub>Actual partial v0.3.0 screenshot · three visible options, not the complete mode list</sub></p>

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
> Releases use community ad-hoc signing and are not notarized with an Apple Developer ID. macOS may display a security warning on first launch. Verify that your download came from this repository's official release page and follow the system prompts.

## Pair for the first time

1. Power on the charger and bind it in the Mi Home app on your phone.
2. Open **Discover & Pair** in CukControl and choose **Pair with Mi Home QR code**.
3. Confirm the login on your phone, then select the charger from the list.
4. Live readings appear after Bluetooth authentication completes.

If you already have device credentials, choose **Enter credentials manually** and provide the Bluetooth address and 24-character hexadecimal TokenHex. The first QR login contacts Xiaomi Cloud; readings and controls after pairing use the local Bluetooth connection.

## Local operation and privacy

Live history is capped at 1,800 device snapshots (about 30 minutes at one sample per second). Chart points stay in memory; individual readings are not written to disk. Completed captures are saved locally, and CSV is created when you export it.

App data lives in `~/Library/Application Support/CuktechTray/`, including device settings, the Mi Home session, logs and captures. Mi Home handles your account password. CukControl does not upload device readings, settings or capture records. First-time QR pairing, update checks and user-initiated downloads contact their respective services.

<details>
<summary>Historical v0.3.0 local run snapshot (not a performance guarantee)</summary>

The previous README reported one run on macOS 27.2.1, arm64: after about 48 minutes, resident memory was about 27.1 MiB, CPU at the instant sampled was 0.1%, and the installed app bundle was 7.2 MB. This is a historical single-run snapshot, not a new measurement or a resource ceiling across devices and workloads.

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
