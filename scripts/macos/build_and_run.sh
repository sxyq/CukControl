#!/bin/bash
# Reuse the native SwiftPM build directory, install CukControl, and run it.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
MODE="${1:-run}"
APP="/Applications/CukControl.app"
BUILD="$ROOT/src/macos/.build"
export CUKTECH_BUILD_TEMP="$BUILD"
export CODE_SIGN_IDENTITY="${CODE_SIGN_IDENTITY:-FrsetDev}"

SWIFT_BUILD=(/usr/bin/nice -n 15 swift build --build-system native -c release -j 1 --package-path "$ROOT/src/macos" \
  --scratch-path "$BUILD" --product CukControl \
  -Xswiftc -j1 -Xswiftc -num-threads -Xswiftc 1 \
  -Xswiftc -disable-batch-mode -Xswiftc -no-whole-module-optimization -Xswiftc -gnone \
  -Xswiftc -module-cache-path -Xswiftc "$(getconf DARWIN_USER_CACHE_DIR)clang/ModuleCache")
if [[ "${2:-}" == --universal ]]; then
  SWIFT_BUILD=(/usr/bin/nice -n 15 swift build --jobs 1 -c release --package-path "$ROOT/src/macos"
    --arch arm64 --arch x86_64 --product CukControl
    -Xswiftc -j1 -Xswiftc -num-threads -Xswiftc 1)
fi
if [[ "$MODE" != --package ]]; then "${SWIFT_BUILD[@]}"; fi
BIN="$("${SWIFT_BUILD[@]}" --show-bin-path)"
bash "$ROOT/scripts/macos/make-app.sh" "$BIN/CukControl" "$BUILD"
if pgrep -x CuktechTray >/dev/null || pgrep -x CukControl >/dev/null; then
  osascript -e 'tell application id "io.github.blank2007.cuktechtray.mac" to quit'
  quitStartedAt=$SECONDS
  while pgrep -x CuktechTray >/dev/null || pgrep -x CukControl >/dev/null; do
    if (( SECONDS - quitStartedAt >= 30 )); then
      printf '%s\n' 'CukControl did not quit within 30 seconds; installation cancelled.' >&2
      exit 1
    fi
    sleep 0.1
  done
fi
mkdir -p "$APP"
rsync -r --delete --exclude='._*' --bwlimit=8192 "$BUILD/CukControl.app/" "$APP/"
case "$MODE" in
  run|--package) open "$APP" ;;
  --logs) open "$APP"; /usr/bin/log stream --info --style compact --predicate 'process == "CukControl"' ;;
  --debug) lldb "$APP/Contents/MacOS/CukControl" ;;
  --verify) open "$APP"; /bin/sleep 1; pgrep -x CukControl ;;
  --build) ;;
esac
