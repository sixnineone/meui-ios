// Package ios is the iOS platform bridge for MeUI.
//
// Build-tagged ios files wrap the SDL3 window adapter and replace selected
// platform.App services with UIKit/Keychain-backed implementations. The
// Objective-C half lives in the Xcode host (MeUIBridge.m) and is linked into the
// same app as the Go c-archive.
package ios
