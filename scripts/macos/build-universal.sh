#!/usr/bin/env bash
# Build both architectures with one job and one Swift compiler thread by default.
#
# Usage: bash scripts/macos/build-universal.sh [package-path]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
pkg="${1:-$ROOT/src/macos}"

build_args=(--jobs "${SWIFT_BUILD_JOBS:-1}" -c release --package-path "$pkg"
  --arch arm64 --arch x86_64 --product CukControl
  -Xswiftc -j1 -Xswiftc -num-threads -Xswiftc 1)
build_dir="$(swift build --show-bin-path "${build_args[@]}")"
swift build "${build_args[@]}"
binary="$build_dir/CukControl"
test -f "$binary" || { echo "universal build did not produce CukControl" >&2; exit 1; }
lipo "$binary" -verify_arch arm64
lipo "$binary" -verify_arch x86_64

ls -l "$binary"
lipo -info "$binary"
