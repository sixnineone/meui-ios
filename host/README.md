# MeUI iOS host (in progress)

This is the Xcode/SDL3 host for running a MeUI scene on iOS. It is **in scope**
but **not yet buildable or device-verified** in this repository: there is no
macOS/Xcode on the development host, and the renderer still needs an iOS GL
context path (the current `mobilegles` non-Android path uses EGL, while iOS
provides EAGL/CGL through SDL).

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

1. **Renderer:** `mobilegles` must gain an iOS GL/EGL context path. SDL3 already
   creates the window/context; the Go renderer needs to use the current context
   instead of its EGL/desktop path.
2. **SDL loading:** `mobilegles` currently `dlopen`s `libSDL3.so`; iOS needs
   either a linked static SDL3 with `RTLD_DEFAULT` symbol lookup or a cgo SDL
   adapter. The latter is the reliable option.
3. **Platform bridge:** lifecycle, safe area, orientation, permissions, files,
   secure storage, connectivity, sharing, notifications, location, media,
   audio, deep links and accessibility still need Objective-C implementations
   matching `platform.App`. The Android adapter is the reference.
4. **CI:** needs a macOS runner.

Do not advertise iOS device support until the renderer builds and a physical
device or simulator run is recorded.
