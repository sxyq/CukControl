<p align="center"><a href="README.md">简体中文</a> · <b>English</b></p>

# CukControl

### A 3D model mapped to the charger's four ports

CukControl is a native macOS app for the CUKTECH 10 Ultra display model AD1204U. Its monitoring home pairs a 3D charger model with live readings for C1, C2, C3, and A. Switch to the chart view to follow power, voltage, current, and accumulated output.

<p align="center">
  <img src="https://img.shields.io/badge/macOS-26%2B-000000.svg" alt="macOS 26+">
  <img src="https://img.shields.io/badge/Swift-5.9-orange.svg" alt="Swift 5.9">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="MIT License"></a>
  <a href="https://github.com/sxyq/CukControl/releases/latest"><img src="https://img.shields.io/github/v/release/sxyq/CukControl" alt="Latest release"></a>
</p>

<p align="center">
  <img src="docs/assets/screenshots/macos/CukControl-v0.3.0-monitor-3d.png" alt="CukControl macOS live monitoring dashboard" width="520">
</p>

## Live chart

<p align="center">
  <img src="docs/assets/screenshots/macos/CukControl-v0.3.0-live-chart.png" alt="CukControl live power chart" width="620">
</p>

## Resource use and local storage

- Live history is capped at 1,800 device snapshots, or about 30 minutes at one sample per second. Chart points stay in memory; the app does not write each reading to disk.
- One local run snapshot: macOS 27.2.1 on arm64, with CukControl 0.3.0 running for about 48 minutes; resident memory was about 27.1 MiB, CPU was 0.1% at the instant sampled, and the installed app bundle was 7.2 MB.
- Completed captures are saved locally as JSON. CSV is created when the user exports it.

## Other features

Pair and manage multiple chargers over BLE, view four-port readings, control port power and charging modes, configure the display and fast-charge protocols, schedule shutdowns, and review or export capture reports.

C3 and A share a power meter and appear as C3+A; their output is counted once.

## Requirements

| Item | Requirement |
| --- | --- |
| System | macOS 26 or later |
| Processor | Apple Silicon or Intel |
| Charger | CUKTECH 10 Ultra display model AD1204U |
| Connection | Bluetooth Low Energy |

## Download and install

Version 0.3.0 includes a Universal app for Apple Silicon and Intel:

- [DMG installer](https://github.com/sxyq/CukControl/releases/download/v0.3.0/CukControl-0.3.0-mac.dmg)
- [ZIP app bundle](https://github.com/sxyq/CukControl/releases/download/v0.3.0/CukControl-0.3.0-mac.zip)

Open the DMG and drag `CukControl.app` to Applications. The release uses community ad-hoc signing and is not notarized with an Apple Developer ID.

## Pair for the first time

1. Power on the charger and bind it in the Mi Home app on your phone.
2. Open **Discover & Pair** in CukControl and allow macOS Bluetooth access.
3. Choose **Pair with Mi Home QR code**, confirm the login on your phone, then select the charger from the list.
4. Live readings appear after Bluetooth authentication completes.

If you already have the device credentials, choose **Enter credentials manually** and provide the Bluetooth address and 24-character hexadecimal TokenHex. The first QR login contacts Xiaomi Cloud; readings and controls after pairing use the local Bluetooth connection.

## Local data and privacy

App data is stored in `~/Library/Application Support/CuktechTray/`. Device settings, the Mi Home session, logs, and completed captures stay on your Mac. Capture records are stored as JSON; CSV files are written to a location you choose. Live chart points remain in memory while the app is running.

Mi Home handles your account password. CukControl does not upload device readings, settings, or capture records. First-time QR pairing, update checks, and downloads initiated by the user contact their respective services.

## Project layout

The repository contains the CukControl macOS source, app resources, build scripts, and project documentation.

| Directory | Contents |
| --- | --- |
| `src/macos/Sources/CuktechCore/` | Mi Home account flow, MIoT protocol, cryptography, device models, and capture data |
| `src/macos/Sources/CuktechBle/` | CoreBluetooth scanning, connections, and device sessions |
| `src/macos/Sources/CuktechTray/` | Menu bar app, pairing wizard, monitoring window, settings, and capture reports |
| `src/macos/Resources/` | App icon, device model assets, and app configuration |
| `src/macos/Tests/` | Swift Package tests |
| `scripts/macos/` | Local run, Universal build, app assembly, and packaging scripts |
| `docs/` | Architecture, requirements, source mapping, protocol notes, and release notes |

The code is split into three targets: `CuktechCore` handles accounts, protocol logic, and capture calculations; `CuktechBle` connects CoreBluetooth to device sessions; `CuktechTray` provides the macOS windows, menu bar, and interface. The app uses SwiftUI, AppKit, Swift Charts, and CoreBluetooth.

## Upstream and related projects

CukControl's code originated from [Blank2007/cuktech-ultra-tray](https://github.com/Blank2007/cuktech-ultra-tray); attribution and its MIT license are recorded in [NOTICE](NOTICE). That project is the upstream BLE charger-control tool. CukControl carries the project lineage into a native macOS app. This repository contains only the CukControl macOS project, not the upstream Windows source or build artifacts.

The following projects informed protocol research or interface decisions; their source is not distributed as part of this repository. See [NOTICE](NOTICE) for attribution details:

- [kairui1108/cuktech-ble-ha](https://github.com/kairui1108/cuktech-ble-ha): a BLE integration for using the charger with Home Assistant; consulted for protocol and control behavior.
- [kairui1108/cuktech-ble-esp32](https://github.com/kairui1108/cuktech-ble-esp32): an ESP32 bridge between the charger and Home Assistant; a reference for BLE bridging.
- [a1287448852/CuktechMac10Ultra](https://github.com/a1287448852/CuktechMac10Ultra): a native macOS menu bar app; a reference for interface organization and app lifecycle.
- [rytilahti/python-miio](https://github.com/rytilahti/python-miio): a Python library and command-line tool for Xiaomi smart appliances, consulted during MIoT protocol research.
- [iStat Menus](https://bjango.com/mac/istatmenus/) and [Stats](https://github.com/exelban/stats): references for menu bar information density and interaction, not code upstreams.

## Build from source

From the repository root:

```sh
./scripts/macos/build_and_run.sh
```

Run the Swift Package tests:

```sh
swift test --package-path src/macos
```

See the [macOS source guide](src/macos/README.md), [system architecture](docs/00-总览/工程架构.md), [product requirements](docs/10-需求/产品需求索引.md), [requirements-to-source map](docs/20-源码实现/需求与源码映射.md), and [documentation index](docs/README.md).

## License

CukControl is licensed under the [MIT License](LICENSE). It is an independent third-party app and is not affiliated with CUKTECH, Xiaomi, or their related brands.
