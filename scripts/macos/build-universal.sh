#!/usr/bin/env bash
# Build a universal (arm64 + x86_64) CukControl binary on a single runner.
#
# Why: GitHub's macos-26 (arm64) runners queue for 10+ minutes and are often
# cancelled before they start, while SwiftPM itself can emit both slices from an
# Intel runner. So we ask for both architectures here and merge the result, which
# keeps ad-hoc ad-hoc signed universal builds reproducible on the stable runner.
#
# Resolve SwiftPM's product directory instead of assuming a build-layout path.
#
# Usage: bash scripts/macos/build-universal.sh [package-path]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
pkg="${1:-$ROOT/src/macos}"

build_args=(-c release --package-path "$pkg" --arch arm64 --arch x86_64 --product CukControl)
if [[ -n "${SWIFT_BUILD_JOBS:-}" ]]; then
  build_args=(--jobs "$SWIFT_BUILD_JOBS" "${build_args[@]}")
fi
build_dir="$(swift build --show-bin-path "${build_args[@]}")"
swift build "${build_args[@]}"
binary="$build_dir/CukControl"
test -f "$binary" || { echo "universal build did not produce CukControl" >&2; exit 1; }
lipo "$binary" -verify_arch arm64
lipo "$binary" -verify_arch x86_64

ls -l "$binary"
lipo -info "$binary"
