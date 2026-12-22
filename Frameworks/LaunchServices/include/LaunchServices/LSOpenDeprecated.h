#pragma once
#include <os/availability.h>
#include <LaunchServices/LSOpen.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kLSLaunchInhibitBGOnly API_DEPRECATED("No longer supported.", macos(10.0, 10.12)) API_UNAVAILABLE(ios, tvos, watchos) = 128,
    kLSLaunchNoParams API_DEPRECATED("No longer supported.", macos(10.0, 10.12)) API_UNAVAILABLE(ios, tvos, watchos) = 2048,
    kLSLaunchStartClassic API_DEPRECATED("No longer supported.", macos(10.0, 10.11)) API_UNAVAILABLE(ios, tvos, watchos) = 131072,
    kLSLaunchInClassic API_DEPRECATED("No longer supported.", macos(10.0, 10.11)) API_UNAVAILABLE(ios, tvos, watchos) = 262144,
    kLSLaunchHasUntrustedContents API_DEPRECATED("No longer supported.", macos(10.4, 10.12)) API_UNAVAILABLE(ios, tvos, watchos) = 4194304
};

#pragma pack(push, 2)
struct LSLaunchFSRefSpec {
    const FSRef *appRef;
    ItemCount numDocs;
    const FSRef *itemRefs;
    const AEDesc *passThruParams;
    LSLaunchFlags launchFlags;
    void *asyncRefCon;
};
#pragma pack(pop)
typedef struct LSLaunchFSRefSpec LSLaunchFSRefSpec API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSOpenFSRef(const FSRef *inRef, FSRef *outLaunchedRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSOpenFromRefSpec(const LSLaunchFSRefSpec *inLaunchSpec, FSRef *outLaunchedRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);

#pragma pack(push, 2)
struct LSApplicationParameters {
    CFIndex version;
    LSLaunchFlags flags;
    const FSRef *application;
    void *asyncLaunchRefCon;
    CFDictionaryRef environment;
    CFArrayRef argv;
    AppleEvent *initialEvent;
};
#pragma pack(pop)
typedef struct LSApplicationParameters LSApplicationParameters API_DEPRECATED("No longer supported.", macos(10.4, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSOpenApplication(const LSApplicationParameters *appParams, ProcessSerialNumber *outPSN) API_DEPRECATED("No longer supported.", macos(10.4, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSOpenItemsWithRole(const FSRef *inItems, CFIndex inItemCount, LSRolesMask inRole, const AEKeyDesc *inAEParam, const LSApplicationParameters *inAppParams, ProcessSerialNumber *outPSNs, CFIndex inMaxPSNCount) API_DEPRECATED("No longer supported.", macos(10.4, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSOpenURLsWithRole(CFArrayRef inURLs, LSRolesMask inRole, const AEKeyDesc *inAEParam, const LSApplicationParameters *inAppParams, ProcessSerialNumber *outPSNs, CFIndex inMaxPSNCount) API_DEPRECATED("No longer supported.", macos(10.4, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
