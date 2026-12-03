# meui-ios

iOS platform bridge for MeUI. This module is **not build-verified**: the
development host has no macOS/Xcode. It contains the Go half of the bridge;
`MeUIBridge.m` in the Xcode host supplies the UIKit/Keychain half.

Implemented in the bridge:

- device and bundle information
- Keychain secure storage
- UIActivityViewController text/URL sharing

Still stubbed by the SDL adapter:

- permissions, connectivity, notifications, location, biometrics
- photo picker/camera, audio capture, accessibility tree
- deep links beyond SDL's delivery

Build the host from the private `flipmode.dev/meui-ios` checkout; see its README.
