#pragma once
#include <os/availability.h>
#include <NetFS/NetFS.h>
#include <CoreFoundation/CFPlugInCOM.h>

#ifdef __cplusplus
extern "C" {
#endif

struct API_UNAVAILABLE(ios, tvos, watchos) NetFSMountInterface_V1 {
    void *_reserved API_UNAVAILABLE(ios, tvos, watchos);
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *) API_UNAVAILABLE(ios, tvos, watchos);
    ULONG (*AddRef)(void *) API_UNAVAILABLE(ios, tvos, watchos);
    ULONG (*Release)(void *) API_UNAVAILABLE(ios, tvos, watchos);
    netfsError (*CreateSessionRef)(void **) API_UNAVAILABLE(ios, tvos, watchos);
    netfsError (*GetServerInfo)(CFURLRef, void *, CFDictionaryRef, CFDictionaryRef *) API_UNAVAILABLE(ios, tvos, watchos);
    netfsError (*ParseURL)(CFURLRef, CFDictionaryRef *) API_UNAVAILABLE(ios, tvos, watchos);
    netfsError (*CreateURL)(CFDictionaryRef, CFURLRef *) API_UNAVAILABLE(ios, tvos, watchos);
    netfsError (*OpenSession)(CFURLRef, void *, CFDictionaryRef, CFDictionaryRef *) API_UNAVAILABLE(ios, tvos, watchos);
    netfsError (*EnumerateShares)(void *, CFDictionaryRef, CFDictionaryRef *) API_UNAVAILABLE(ios, tvos, watchos);
    netfsError (*Mount)(void *, CFURLRef, CFStringRef, CFDictionaryRef, CFDictionaryRef *) API_UNAVAILABLE(ios, tvos, watchos);
    netfsError (*Cancel)(void *) API_UNAVAILABLE(ios, tvos, watchos);
    netfsError (*CloseSession)(void *) API_UNAVAILABLE(ios, tvos, watchos);
    netfsError (*GetMountInfo)(CFStringRef, CFDictionaryRef *) API_UNAVAILABLE(ios, tvos, watchos);
};
typedef struct NetFSMountInterface_V1 NetFSMountInterface_V1 API_UNAVAILABLE(ios, tvos, watchos);

typedef struct API_UNAVAILABLE(ios, tvos, watchos) {
    void *_interface API_UNAVAILABLE(ios, tvos, watchos);
    CFUUIDRef _factoryID API_UNAVAILABLE(ios, tvos, watchos);
    UInt32 _refCount API_UNAVAILABLE(ios, tvos, watchos);
} NetFSInterface API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios, tvos, watchos) extern ULONG NetFSInterface_AddRef(void *);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios, tvos, watchos) extern ULONG NetFSInterface_Release(void *);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios, tvos, watchos) extern NetFSInterface *NetFS_CreateInterface(CFUUIDRef factoryID, void *interfaceFTbl);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios, tvos, watchos) extern HRESULT NetFSQueryInterface(void *, REFIID iid, LPVOID *ppv);

#ifdef __cplusplus
}
#endif
