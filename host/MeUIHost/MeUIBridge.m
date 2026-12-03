#import <UIKit/UIKit.h>
#import <Security/Security.h>
#import <stdlib.h>
#import <string.h>
#import "meui_ios_bridge.h"

static NSString *const kService = @"dev.meui.secure";

static char *MeUICopy(NSString *s) {
    return strdup((s ?: @"").UTF8String);
}

char *meui_ios_device_model(void) {
    return MeUICopy([[UIDevice currentDevice] model]);
}

char *meui_ios_system_version(void) {
    return MeUICopy([[UIDevice currentDevice] systemVersion]);
}

char *meui_ios_locale(void) {
    return MeUICopy([[NSLocale currentLocale] localeIdentifier]);
}

char *meui_ios_bundle_id(void) {
    return MeUICopy([[NSBundle mainBundle] bundleIdentifier]);
}

char *meui_ios_app_version(void) {
    NSDictionary *info = [[NSBundle mainBundle] infoDictionary];
    NSString *v = info[@"CFBundleShortVersionString"];
    NSString *b = info[@"CFBundleVersion"];
    return MeUICopy(b.length ? [NSString stringWithFormat:@"%@ (%@)", v ?: @"", b] : (v ?: @""));
}

int meui_ios_keychain_set(const char *key, const void *data, size_t len) {
    if (key == NULL) return -1;
    NSString *k = [NSString stringWithUTF8String:key];
    NSDictionary *q = @{(__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
                        (__bridge id)kSecAttrService: kService,
                        (__bridge id)kSecAttrAccount: k};
    SecItemDelete((__bridge CFDictionaryRef)q);
    NSData *d = [NSData dataWithBytes:data length:len];
    NSMutableDictionary *add = [q mutableCopy];
    add[(__bridge id)kSecValueData] = d;
    add[(__bridge id)kSecAttrAccessible] = (__bridge id)kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly;
    return SecItemAdd((__bridge CFDictionaryRef)add, NULL) == errSecSuccess ? 0 : -1;
}

void *meui_ios_keychain_get(const char *key, size_t *out_len) {
    if (key == NULL || out_len == NULL) return NULL;
    *out_len = 0;
    NSString *k = [NSString stringWithUTF8String:key];
    NSDictionary *q = @{(__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
                        (__bridge id)kSecAttrService: kService,
                        (__bridge id)kSecAttrAccount: k,
                        (__bridge id)kSecReturnData: @YES,
                        (__bridge id)kSecMatchLimit: (__bridge id)kSecMatchLimitOne};
    CFTypeRef result = NULL;
    if (SecItemCopyMatching((__bridge CFDictionaryRef)q, &result) != errSecSuccess || result == NULL) {
        return NULL;
    }
    NSData *d = (__bridge_transfer NSData *)result;
    void *p = malloc(d.length ? d.length : 1);
    if (p == NULL) return NULL;
    memcpy(p, d.bytes, d.length);
    *out_len = d.length;
    return p;
}

int meui_ios_keychain_delete(const char *key) {
    if (key == NULL) return -1;
    NSString *k = [NSString stringWithUTF8String:key];
    NSDictionary *q = @{(__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
                        (__bridge id)kSecAttrService: kService,
                        (__bridge id)kSecAttrAccount: k};
    OSStatus s = SecItemDelete((__bridge CFDictionaryRef)q);
    return (s == errSecSuccess || s == errSecItemNotFound) ? 0 : -1;
}

int meui_ios_share(const char *text, const char *url) {
    NSString *t = text ? [NSString stringWithUTF8String:text] : nil;
    NSString *u = url ? [NSString stringWithUTF8String:url] : nil;
    NSMutableArray *items = [NSMutableArray array];
    if (t.length) [items addObject:t];
    if (u.length) {
        NSURL *URL = [NSURL URLWithString:u];
        if (URL) [items addObject:URL];
    }
    if (items.count == 0) return -1;

    __block int result = 0;
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *window = nil;
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]]) {
                for (UIWindow *w in ((UIWindowScene *)scene).windows) {
                    if (w.isKeyWindow) { window = w; break; }
                }
            }
            if (window) break;
        }
        UIViewController *vc = window.rootViewController;
        if (vc == nil) { result = -1; return; }
        UIActivityViewController *a = [[UIActivityViewController alloc] initWithActivityItems:items applicationActivities:nil];
        a.popoverPresentationController.sourceView = vc.view;
        a.popoverPresentationController.sourceRect = CGRectMake(vc.view.bounds.size.width / 2, vc.view.bounds.size.height / 2, 1, 1);
        [vc presentViewController:a animated:YES completion:nil];
    });
    return result;
}
