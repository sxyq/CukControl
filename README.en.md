<p align="center"><a href="README.md">简体中文</a> · <b>English</b></p>

<h1 align="center"><img src="src/macos/Resources/AppIcon.png" alt="" width="52"> CukControl</h1>

CukControl is a native macOS utility for personal use with the CUKTECH 10 Ultra display model (AD1204U).

## Features

- Monitor total output and per-port voltage, current, power, sample time, and negotiated charging protocols across a unified frosted-glass menu bar panel, 3D dashboard entity pills, live captures, and historical reports, paired with a 6-step spotlight onboarding guide and connection confirmation animations.
- The dashboard opens with the sidebar hidden. Hover over the top-left sidebar button to see history and settings, click to pin, and switch devices from the inline bottom drawer.
- Built-in dashboard and report insights show real-time 120 W power allocation, cumulative energy bars, energy growth curves, and power/voltage phase distributions. The trend header shows peak power, average power under load, and energy across all ports (shared C3+A readings count once).
- Record all four ports manually or enable automatic charging summaries with saved modes, cable styles, and negotiated protocols. Reports support smoothed trend/envelope curves, drag-to-zoom, in-place drill-down into single-port details, session comparison, and CSV export.
- Control port power, charging mode, and charger hardware settings over Bluetooth; configure realistic cable material presets, local shutdown schedules, GitHub Release update checks, and conditional macOS notifications.
- Classic view loads the 3D model on demand. Drag to rotate, double-click to reset, click the prongs to fold them, tap the touch key to change pages or hold it to rotate the display. These actions affect only the preview.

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

Some prong recess and hinge dimensions are estimates. Precise factory references for some display pages are unavailable. Bluetooth readings depend on firmware. The preview omits the thermal page because the current protocol supplies no temperature data.

## Origin and acknowledgements

[MIT License](LICENSE). The project originated from [Blank2007/cuktech-ultra-tray](https://github.com/Blank2007/cuktech-ultra-tray). Full attribution and license terms are in [NOTICE](NOTICE). This independent project is not affiliated with CUKTECH, Xiaomi or their related brands.
