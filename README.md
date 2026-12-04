# meui-ios

iOS platform bridge and Xcode/SDL3 host for MeUI. The public repository contains
both the Go bridge and the host under `host/`.

## Build status

Verified in GitHub Actions:

- Go c-archive for `ios/arm64`;
- SDL3 iOS `xcframework` from SDL 3.4.2;
- Xcode `MeUIHost` application (Xcode 16.4/iOS 18.5, later Xcode 26.6);
- arm64-only iPhone simulator application.

The simulator app can be installed and launched. A pre-fix launch failed with
`There can only be one UIApplication instance`; the host now defines
`SDL_MAIN_HANDLED`, disables the Xcode debug dylib and builds Release arm64. The
post-fix launch has **not** been recorded: GitHub macOS simulator jobs queued
and were cancelled before getting a runner.

No physical-device run has been recorded.

## Implemented in the bridge

- device and bundle information;
- Keychain secure storage;
- `UIActivityViewController` text/URL sharing.

## Still stubbed by the SDL adapter

- permissions, connectivity, notifications, location, biometrics;
- photo picker/camera, audio capture, accessibility tree;
- deep links beyond SDL's delivery;
- UIKit lifecycle and safe-area forwarding beyond what SDL provides.

See [`host/README.md`](host/README.md) for the Xcode build.

## Install

```sh
go get github.com/sixnineone/meui-ios@v0.1.3
```

Build-tagged files are compiled only for `GOOS=ios`. The host uses a local
`replace` to this module.

MIT.
