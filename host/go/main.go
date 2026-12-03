//go:build ios

// Command meui-ios is the Go half of the iOS host. The Xcode target links the
// c-archive and SDL3's SDL_RunApp calls meui_main.
package main

/*
#include <stdlib.h>
*/
import "C"

import (
	_ "embed"
	"fmt"
	"os"

	"github.com/sixnineone/meui"
	"github.com/sixnineone/meui-ios"
	"github.com/sixnineone/meui-mobile"
	"github.com/sixnineone/meui/graphics"
	"github.com/sixnineone/meui/view"
)

//go:embed app.qml
var appQML string

//export meui_main
func meui_main(argc C.int, argv **C.char) C.int {
	if err := run(); err != nil {
		fmt.Fprintf(os.Stderr, "meui-ios: %v\n", err)
		return 1
	}
	return 0
}

func run() error {
	scene, err := view.Parse(appQML, "ios-light", 390, 844)
	if err != nil {
		return err
	}
	shell, ok := scene.Get("shell").(*mobile.Shell)
	if !ok {
		return fmt.Errorf("app.qml has no MobileShell named shell")
	}
	shell.SetStyle(mobile.IOS)
	root, ok := scene.Root.(*meui.Window)
	if !ok {
		return fmt.Errorf("root is %T, want *meui.Window", scene.Root)
	}

	backend := ios.NewApp()
	app := meui.NewApp(backend, meui.AppOptions{Title: "MeUI iOS"})
	wnd, err := app.AddWindow(root, meui.WindowOptions{
		NoChrome: true,
		Title:    "MeUI iOS",
		Size:     graphics.NewSize(390, 844),
	})
	if err != nil {
		return err
	}
	shell.Bind(wnd, root, mobile.NewServices(backend))
	return app.Run()
}

// main satisfies -buildmode=c-archive. SDL_RunApp is the real entry point.
func main() {}
