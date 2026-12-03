#ifndef MEUI_IOS_BRIDGE_H
#define MEUI_IOS_BRIDGE_H

#include <stddef.h>

char *meui_ios_device_model(void);
char *meui_ios_system_version(void);
char *meui_ios_locale(void);
char *meui_ios_bundle_id(void);
char *meui_ios_app_version(void);

int meui_ios_keychain_set(const char *key, const void *data, size_t len);
void *meui_ios_keychain_get(const char *key, size_t *out_len);
int meui_ios_keychain_delete(const char *key);

int meui_ios_share(const char *text, const char *url);

#endif
