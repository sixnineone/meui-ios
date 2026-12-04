# MeUI iOS host

This is the Xcode/SDL3 host for running a MeUI scene on iOS.

The Go c-archive and Xcode application build on GitHub Actions
`macos-15-intel` with Xcode 16.4 and the iOS 18.5 SDK. The app has not been run
on a device or simulator, and the platform bridge is still incomplete.

The source here is the integration skeleton: a Go `c-archive` entry point,
SDL3's `SDL_RunApp` boot path, XcodeGen project description, and a minimal mobile
scene. Treat it as a starting point for a macOS build machine, not as a working
iOS release.

## Requirements

- macOS with Xcode 15+ and the iOS 17 SDK
- XcodeGen (`brew install xcodegen`)
- SDL3 `SDL3.xcframework` in `Frameworks/`
- Go 1.25+
- `meui`, `meui-gl`, `mobilegles` and `meui-mobile` modules at the versions in
  `go/go.mod`

## Build

```sh
cd go
go mod tidy
cd ..
xcodegen generate
./scripts/build-go.sh
open MeUIHost.xcodeproj
```

`build-go.sh` produces `build/libmeui.a`; the Xcode target links it and the
SDL3 xcframework. The app's `main.m` calls `SDL_RunApp` with the Go-exported
`meui_main`.

## Known blockers

1. **Runtime verification:** the app builds but has not been launched. The iOS
   SDL symbol lookup from the main program handle is unverified at runtime.
2. **Platform bridge:** lifecycle, safe area, orientation, permissions, files,
   secure storage, connectivity, sharing, notifications, location, media,
   audio, deep links and accessibility still need Objective-C implementations
   matching `platform.App`. The Android adapter is the reference.
4. **CI:** needs a macOS runner.

Do not advertise iOS device support until the renderer builds and a physical
device or simulator run is recorded.
Fri Dec  4 02:43:59 AM SAST 2026
Fri Dec  4 06:53:39 AM SAST 2026
Fri Dec  4 07:25:10 AM SAST 2026
