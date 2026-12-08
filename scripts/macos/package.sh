#!/usr/bin/env bash
# 把 dist/CukControl.app 打成一个能直接分发的 zip。
# 用 zip 而不是 tar：macOS 自带的「归档实用工具」双击就解，解出来就是 .app。
set -euo pipefail

APP_DIR="${1:-dist}"
APP="${APP_DIR}/CukControl.app"

if [ ! -d "$APP" ]; then
  echo "找不到 $APP，先跑 make-app.sh" >&2
  exit 1
fi

VERSION="${2:-}"
if [ -z "$VERSION" ]; then
  VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")"
fi

ZIP="${3:-${APP_DIR}/CukControl-${VERSION}-mac.zip}"
DMG="${APP_DIR}/CukControl-${VERSION}-mac.dmg"

# 单串行归档：每块不超过 1 MiB，读 16 MiB/s、写 8 MiB/s。
/usr/bin/nice -n 15 /usr/bin/python3 - "$APP" "$ZIP" <<'PY'
import os
import stat
import sys
import time
import zipfile
from pathlib import Path

BLOCK = 1024 * 1024

class ArchiveOutput:
    def __init__(self, raw):
        self.raw = raw

    def write(self, data):
        written = 0
        for offset in range(0, len(data), BLOCK):
            chunk = memoryview(data)[offset:offset + BLOCK]
            time.sleep(len(chunk) / (8 * BLOCK))
            written += self.raw.write(chunk)
        return written

    def tell(self):
        return self.raw.tell()

    def seek(self, *args):
        return self.raw.seek(*args)

    def flush(self):
        self.raw.flush()

app = Path(sys.argv[1])
with open(sys.argv[2], "w+b", buffering=0) as raw:
    with zipfile.ZipFile(ArchiveOutput(raw), "w", zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for path in [app, *sorted(app.rglob("*"))]:
            if path.name.startswith("._"):
                continue
            metadata = path.lstat()
            name = path.relative_to(app.parent).as_posix()
            if stat.S_ISDIR(metadata.st_mode):
                name += "/"
            info = zipfile.ZipInfo(name, time.localtime(metadata.st_mtime)[:6])
            info.create_system = 3
            info.external_attr = metadata.st_mode << 16
            info.compress_type = zipfile.ZIP_DEFLATED
            info._compresslevel = 9
            if stat.S_ISLNK(metadata.st_mode):
                archive.writestr(info, os.fsencode(os.readlink(path)))
            elif stat.S_ISDIR(metadata.st_mode):
                info.external_attr |= 0x10
                archive.writestr(info, b"")
            else:
                info.file_size = metadata.st_size
                with path.open("rb", buffering=0) as source, archive.open(info, "w") as target:
                    while True:
                        chunk = source.read(BLOCK)
                        if not chunk:
                            break
                        time.sleep(len(chunk) / (16 * BLOCK))
                        target.write(chunk)
PY

hdiutil create -volname CukControl -srcfolder "$APP" -ov -format UDZO "$DMG"
ls -l "$ZIP" "$DMG"
