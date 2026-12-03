#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
CC="$(xcrun --sdk iphoneos -f clang)"
mkdir -p "$ROOT/build"

cd "$ROOT/go"
CGO_ENABLED=1 GOOS=ios GOARCH=arm64 \
  CC="$CC" \
  CGO_CFLAGS="-isysroot $SDK -miphoneos-version-min=17.0 -fembed-bitcode" \
  CGO_LDFLAGS="-isysroot $SDK -miphoneos-version-min=17.0" \
  go build -buildmode=c-archive -o "$ROOT/build/libmeui.a" .
