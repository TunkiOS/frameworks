#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFURL.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern OSStatus CSBackupSetItemExcluded(CFURLRef item, Boolean exclude, Boolean excludeByPath) API_AVAILABLE(macos(10.5));
extern Boolean CSBackupIsItemExcluded(CFURLRef item, Boolean *excludeByPath) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
