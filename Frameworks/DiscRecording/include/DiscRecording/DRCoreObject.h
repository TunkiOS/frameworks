#pragma once
#include <os/availability.h>

typedef CFTypeRef DRTypeRef;
typedef const void *(*DRRefConRetainCallback)(const void *);
typedef void (*DRRefConReleaseCallback)(const void *);

#ifdef __cplusplus
extern "C" {
#endif

struct DRRefConCallbacks {
    unsigned long version;
    DRRefConRetainCallback retain;
    DRRefConReleaseCallback release;
};
typedef struct DRRefConCallbacks DRRefConCallbacks;
extern const DRRefConCallbacks kDRRefConCFTypeCallbacks;
extern void DRSetRefCon(DRTypeRef ref, void *refCon, const DRRefConCallbacks *callbacks) API_AVAILABLE(macos(10.2));
extern void *DRGetRefCon(DRTypeRef ref) API_AVAILABLE(macos(10.2));
extern CFStringRef DRCopyLocalizedStringForValue(CFStringRef value) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
