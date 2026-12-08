# CukControl

CukControl is a native macOS app for the CUKTECH 10 Ultra.

## Source

- <code>src/macos/Sources/CuktechCore/</code>: account, device models, protocol, encryption, history, and capture logic.
- <code>src/macos/Sources/CuktechBle/</code>: CoreBluetooth scanning, connections, and device sessions.
- <code>src/macos/Sources/CuktechTray/</code>: app lifecycle, menu bar, pairing, monitoring, settings, charts, and capture views.
- <code>src/macos/Resources/</code>: app icon and device imagery.

## Build

- Build and run: <code>./scripts/macos/build_and_run.sh</code>.
- Assemble a Universal app: <code>bash scripts/macos/build-universal.sh src/macos</code>.
- Package a release: <code>bash scripts/macos/package.sh dist</code>.

## Data and documentation

User configuration, login sessions, logs, and completed captures are stored in <code>~/Library/Application Support/CuktechTray/</code>; never add them to Git.

System structure, requirements, source mapping, and protocol notes are indexed in <code>docs/README.md</code>. The project is distributed under MIT; keep attribution in <code>NOTICE</code>.
