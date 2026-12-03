//go:build ios

package ios

/*
#include <stdlib.h>
#include "meui_ios_bridge.h"
*/
import "C"

import (
	"errors"
	"runtime"
	"unsafe"

	"github.com/sixnineone/meui/platform"
)

func cString(p *C.char) string {
	if p == nil {
		return ""
	}
	defer C.free(unsafe.Pointer(p))
	return C.GoString(p)
}

func iosDeviceInfo() (platform.DeviceInfo, bool) {
	model := cString(C.meui_ios_device_model())
	if model == "" {
		return platform.DeviceInfo{}, false
	}
	return platform.DeviceInfo{
		Manufacturer: "Apple",
		Model:        model,
		OSName:       "iOS",
		OSVersion:    cString(C.meui_ios_system_version()),
		Locale:       cString(C.meui_ios_locale()),
		AppID:        cString(C.meui_ios_bundle_id()),
		AppVersion:   cString(C.meui_ios_app_version()),
	}, true
}

type keychain struct{}

func (keychain) Get(key string) ([]byte, error) {
	ck := C.CString(key)
	defer C.free(unsafe.Pointer(ck))
	var n C.size_t
	p := C.meui_ios_keychain_get(ck, &n)
	if p == nil {
		return nil, platform.ErrSecureNotFound
	}
	defer C.free(p)
	return C.GoBytes(p, C.int(n)), nil
}

func (keychain) Set(key string, value []byte) error {
	ck := C.CString(key)
	defer C.free(unsafe.Pointer(ck))
	var p unsafe.Pointer
	if len(value) > 0 {
		p = unsafe.Pointer(&value[0])
	}
	if C.meui_ios_keychain_set(ck, p, C.size_t(len(value))) != 0 {
		return errors.New("ios: keychain write failed")
	}
	return nil
}

func (keychain) Delete(key string) error {
	ck := C.CString(key)
	defer C.free(unsafe.Pointer(ck))
	if C.meui_ios_keychain_delete(ck) != 0 {
		return errors.New("ios: keychain delete failed")
	}
	return nil
}

type shareSheet struct{}

func (shareSheet) Text(text, url string) error {
	ct, cu := C.CString(text), C.CString(url)
	defer C.free(unsafe.Pointer(ct))
	defer C.free(unsafe.Pointer(cu))
	if C.meui_ios_share(ct, cu) != 0 {
		return errors.New("ios: share sheet unavailable")
	}
	return nil
}

func (shareSheet) File(ref platform.FileRef, text string) error {
	// File sharing needs a document-picker-backed ref; not wired yet.
	return errors.New("ios: file sharing is not implemented")
}

var _ = runtime.GOOS
