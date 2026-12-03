# meui-ios

iOS platform bridge for MeUI. The Go c-archive and Xcode host build on GitHub
Actions `macos-15-intel` with Xcode 16.4 and the iOS 18.5 SDK. The app has not
been run on a device or simulator. `MeUIBridge.m` in the Xcode host supplies the
UIKit/Keychain half.

Implemented in the bridge:

- device and bundle information
- Keychain secure storage
- UIActivityViewController text/URL sharing

Still stubbed by the SDL adapter:

- permissions, connectivity, notifications, location, biometrics
- photo picker/camera, audio capture, accessibility tree
- deep links beyond SDL's delivery

Build the host from the private `flipmode.dev/meui-ios` checkout; see its README.
