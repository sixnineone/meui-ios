//go:build ios

package ios

import (
	"github.com/sixnineone/meui-gl/sdl3"
	"github.com/sixnineone/meui/platform"
)

// App is the iOS backend: SDL owns the window and GL surface, while the methods
// below provide the services that need UIKit or Security.framework.
type App struct {
	*sdl3.App
}

// NewApp constructs the iOS backend.
func NewApp() *App { return &App{App: sdl3.NewApp()} }

// DeviceInfo describes the device and bundle.
func (a *App) DeviceInfo() platform.DeviceInfo {
	if info, ok := iosDeviceInfo(); ok {
		return info
	}
	return a.App.DeviceInfo()
}

// SecureStorage is the iOS Keychain.
func (a *App) SecureStorage() (platform.SecureStorage, bool) {
	return keychain{}, true
}

// Share opens UIActivityViewController.
func (a *App) Share() (platform.Share, bool) { return shareSheet{}, true }

var _ platform.App = (*App)(nil)
