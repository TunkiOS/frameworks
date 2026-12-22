#pragma once
#include <os/availability.h>
#include <AE/AE.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) LSLaunchFlags : OptionBits;
typedef enum LSLaunchFlags LSLaunchFlags;

enum LSLaunchFlags : OptionBits {
    kLSLaunchDefaults = 1,
    kLSLaunchAndPrint = 2,
    kLSLaunchAndDisplayErrors = 64,
    kLSLaunchDontAddToRecents = 256,
    kLSLaunchDontSwitch = 512,
    kLSLaunchAsync = 65536,
    kLSLaunchNewInstance = 524288,
    kLSLaunchAndHide = 1048576,
    kLSLaunchAndHideOthers = 2097152
};
#else
typedef OptionBits LSLaunchFlags;

enum {
    kLSLaunchDefaults = 1,
    kLSLaunchAndPrint = 2,
    kLSLaunchAndDisplayErrors = 64,
    kLSLaunchDontAddToRecents = 256,
    kLSLaunchDontSwitch = 512,
    kLSLaunchAsync = 65536,
    kLSLaunchNewInstance = 524288,
    kLSLaunchAndHide = 1048576,
    kLSLaunchAndHideOthers = 2097152
};
#endif

#pragma pack(push, 2)
struct LSLaunchURLSpec {
    CFURLRef _Nullable appURL;
    CFArrayRef _Nullable itemURLs;
    const AEDesc * _Nullable passThruParams;
    LSLaunchFlags launchFlags;
    void * _Nullable asyncRefCon;
};
#pragma pack(pop)
typedef struct LSLaunchURLSpec LSLaunchURLSpec API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSOpenCFURLRef(CFURLRef _Nonnull inURL, CFURLRef _Nullable * _Nullable outLaunchedURL) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSOpenFromURLSpec(const LSLaunchURLSpec * _Nonnull inLaunchSpec, CFURLRef _Nullable * _Nullable outLaunchedURL) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif

#include <LaunchServices/LSOpenDeprecated.h>
