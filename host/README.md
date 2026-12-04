# MeUI iOS host

Xcode/SDL3 host for running a MeUI scene on iOS. It links the Go c-archive,
SDL3 as an xcframework and the Objective-C bridge.

## Build status

GitHub Actions builds all of this successfully:

- Go `c-archive` (`GOOS=ios`, `GOARCH=arm64`, `CGO_ENABLED=1`);
- SDL3 `xcframework` built from SDL 3.4.2;
- `MeUIHost` for device and arm64 simulator;
- arm64-only Release simulator app.

The app installs on the simulator; a pre-fix launch started and then crashed with
`There can only be one UIApplication instance`; `main.m` now defines
`SDL_MAIN_HANDLED` before including `SDL_main.h`, and the project disables
`ENABLE_DEBUG_DYLIB`/`ENABLE_PREVIEWS`. A post-fix launch is still pending
because GitHub macOS simulator jobs were repeatedly cancelled while queued.

No physical-device run has been recorded.

## Layout

```text
go/                 Go c-archive entry point and scene
MeUIHost/           main.m, Info.plist, MeUIBridge.m
project.yml         XcodeGen project
scripts/build-go.sh device and simulator c-archive
Frameworks/         SDL3.xcframework (built in CI)
```

## Requirements

- macOS with Xcode 15+ and the iOS 17 SDK (CI currently uses Xcode 26.6)
- XcodeGen (`brew install xcodegen`)
- SDL3 `SDL3.xcframework` in `Frameworks/`
- Go 1.25+
- `meui`, `meui-gl`, `meui-mobile`, `meui-ios` at the versions in `go/go.mod`

## Build

```sh
cd go
go mod tidy
cd ..
xcodegen generate
./scripts/build-go.sh
open MeUIHost.xcodeproj
```

`build-go.sh` produces `build/libmeui.a`; the Xcode target links it and the SDL3
xcframework. `PLATFORM_NAME` selects the device or simulator c-archive target.
`main.m` calls `SDL_RunApp` with the Go-exported `meui_main`.

## Remaining blockers

1. **Post-fix simulator/device launch:** builds pass, but no clean post-fix
   runtime log exists yet.
2. **Platform services:** lifecycle, safe area, orientation, permissions, files,
   secure storage, connectivity, sharing, notifications, location, media, audio,
   deep links and accessibility still need Objective-C implementations matching
   `platform.App`. The Android adapter is the reference.
3. **Device signing/runtime:** no device provisioning or run has been recorded.
