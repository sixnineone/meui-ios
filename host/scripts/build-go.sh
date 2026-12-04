#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SDK_NAME="${PLATFORM_NAME:-iphoneos}"
TARGET="arm64-apple-ios17.0"
MIN_FLAG="-miphoneos-version-min=17.0"
if [ "$SDK_NAME" = "iphonesimulator" ]; then
  TARGET="arm64-apple-ios17.0-simulator"
  MIN_FLAG="-mios-simulator-version-min=17.0"
fi
SDK="$(xcrun --sdk "$SDK_NAME" --show-sdk-path)"
CC="$(xcrun --sdk "$SDK_NAME" -f clang)"
mkdir -p "$ROOT/build"

cd "$ROOT/go"
CGO_ENABLED=1 GOOS=ios GOARCH=arm64 \
  CC="$CC" \
  CGO_CFLAGS="-isysroot $SDK -target $TARGET $MIN_FLAG -fembed-bitcode" \
  CGO_LDFLAGS="-isysroot $SDK -target $TARGET $MIN_FLAG" \
  go build -buildmode=c-archive -o "$ROOT/build/libmeui.a" .
