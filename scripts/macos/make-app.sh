#!/bin/bash
# 把 swift build 出来的裸 Mach-O 组装成 .app，并签名。
#
# 用法：bash scripts/macos/make-app.sh <built-binary> <output-dir>
#   例：bash scripts/macos/make-app.sh "$BIN" dist
#
# SwiftPM 只产出可执行文件；此脚本补齐 App 的图标、版本和蓝牙用途说明。
# 主窗口与菜单栏共享一个进程。CODE_SIGN_IDENTITY 可指定本机签名身份。
# 注意 codesign --deep 自 macOS 13 起不再用于签名，这里只签最外层。
set -euo pipefail
export COPYFILE_DISABLE=1

BIN="${1:?usage: make-app.sh <binary> <outdir>}"
OUT="${2:?usage: make-app.sh <binary> <outdir>}"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
PACKAGE="$ROOT/src/macos"
APP="$OUT/CukControl.app"
TEMP="${CUKTECH_BUILD_TEMP:-$PACKAGE/.build}"

test -f "$BIN" || { echo "missing binary: $BIN" >&2; exit 1; }

mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
rsync --bwlimit=8192 "$BIN" "$APP/Contents/MacOS/CukControl"
rsync --bwlimit=8192 "$PACKAGE/Resources/Info.plist" "$APP/Contents/Info.plist"
chmod +x "$APP/Contents/MacOS/CukControl"
# 发布包不携带本地符号和调试表；保留 Swift 运行时元数据及动态符号。
/usr/bin/strip -S -x "$APP/Contents/MacOS/CukControl"
rsync --bwlimit=8192 "$PACKAGE/Resources/UltraTree-device.png" "$APP/Contents/Resources/UltraTree-device.png"

# 复用未变更的正式图标；仅在图标源码更新时重新生成。
echo "== 图标 =="
mkdir -p "$TEMP"
ICONSET="$TEMP/AppIcon.iconset"
ICON="$TEMP/AppIcon.icns"
SOURCE_ICON="$PACKAGE/Resources/AppIcon.png"
if [[ ! -f "$ICON" || "$HERE/make-icon.swift" -nt "$ICON" || "$SOURCE_ICON" -nt "$ICON" ]]; then
    if [[ ! -f "$TEMP/make-icon" || "$HERE/make-icon.swift" -nt "$TEMP/make-icon" ]]; then
        "${SWIFT_EXEC:-$(xcrun --find swiftc)}" -target "$(uname -m)-apple-macosx13.0" -sdk "$(xcrun --sdk macosx --show-sdk-path)" -j1 -num-threads 1 -module-cache-path "$TEMP/modules" "$HERE/make-icon.swift" -o "$TEMP/make-icon"
    fi
    "$TEMP/make-icon" "$ICONSET" "$SOURCE_ICON"
    xcrun iconutil -c icns "$ICONSET" -o "$ICON"
fi
rsync --bwlimit=8192 "$ICON" "$APP/Contents/Resources/AppIcon.icns"

# 版本号源头是 Sources/CuktechCore/App/BuildInfo.swift。
VER="$("$APP/Contents/MacOS/CukControl" --version)"
/usr/bin/sed -i '' "s/__VERSION__/$VER/g" "$APP/Contents/Info.plist"
SOURCE_REVISION="$(git -C "$ROOT" rev-parse HEAD)"
/usr/libexec/PlistBuddy -c "Add :CukControlSourceRevision string $SOURCE_REVISION" "$APP/Contents/Info.plist"

# exFAT 的扩展属性副文件复制到 APFS 后成为普通资源，签名前后仅清理当前包。
/usr/bin/find "$APP" -type f -name '._*' -delete
codesign --force -s "${CODE_SIGN_IDENTITY:--}" "$APP"
/usr/bin/find "$APP" -type f -name '._*' -delete
codesign --verify --verbose "$APP"

echo "app=$APP"
du -sh "$APP"
