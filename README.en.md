<p align="center"><a href="README.md">简体中文</a> · <b>English</b></p>

<h1 align="center"><img src="src/macos/Resources/AppIcon.png" alt="" width="52"> CukControl</h1>

CukControl is a native macOS utility for personal use with the CUKTECH 10 Ultra display model (AD1204U).

## Features

- View live power, voltage, current and connection state for all four USB ports.
- See port locations on the 3D charger; drag to rotate, double-click to reset, and interact with the physical prongs and screen touch key.
- Manage port power, charging modes and device settings over BLE; view live charts, output summaries and capture history.
- Native macOS window and title bar; monitoring, charging-mode selection and expanded preview share one model with continuous transitions.
- Chart power, voltage, current, Wh and mAh, or combine three plots with independent Y axes. Shared C3+A metering is counted once.

## Actual application screens

Monitoring, charging modes and 3D preview, captured on the historical macOS 0.3.1 release.

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-monitor.png" alt="CukControl running monitor window" width="620"></p>

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-mode.png" alt="CukControl running charging modes" width="620"></p>

<p align="center"><img src="docs/assets/screenshots/macos/CukControl-2026-12-19-v0.3.1-preview.png" alt="CukControl running expanded 3D preview" width="620"></p>

## Build and install locally

Requires macOS 26 or later, the Swift 6.4 toolchain, and an Apple Silicon or Intel Mac. From the repository root:

```sh
bash scripts/macos/build_and_run.sh --verify --universal
```

The script builds a Universal Release, verifies its signature, installs to `/Applications/CukControl.app` and launches it. See the [development guide](docs/40-开发维护/README.md) for details.

## Documentation

[Full documentation index](docs/README.md) covers requirements, source code, open tasks, performance and maintenance.

Historical downloads: [DMG](https://github.com/sxyq/CukControl/releases/download/macos-v0.3.1/CukControl-0.3.1-mac.dmg) · [ZIP](https://github.com/sxyq/CukControl/releases/download/macos-v0.3.1/CukControl-0.3.1-mac.zip) · [macOS v0.3.1](https://github.com/sxyq/CukControl/releases/tag/macos-v0.3.1)

## Known limitations

Some prong recess and hinge dimensions are model estimates. Visual scale, rapid reversal behavior and correspondence to the physical device still require user acceptance on the current build. Precise factory references for some screen pages are unavailable. BLE features depend on firmware and confirmed protocol fields. Thermal status follows protocol fields actually returned by the charger.

## Origin and acknowledgements

[MIT License](LICENSE). The project originated from [Blank2007/cuktech-ultra-tray](https://github.com/Blank2007/cuktech-ultra-tray). Full attribution and license terms are in [NOTICE](NOTICE). This independent project is not affiliated with CUKTECH, Xiaomi or their related brands.
