#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kAHInternalErr = -10790,
    kAHInternetConfigPrefErr = -10791
};
typedef SInt16 AHTOCType;

enum {
    kAHTOCTypeUser = 0,
    kAHTOCTypeDeveloper = 1
};
extern OSStatus AHSearch(CFStringRef bookname, CFStringRef query);
extern OSStatus AHGotoMainTOC(AHTOCType toctype) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern OSStatus AHGotoPage(CFStringRef bookname, CFStringRef path, CFStringRef anchor);
extern OSStatus AHLookupAnchor(CFStringRef bookname, CFStringRef anchor);
extern OSStatus AHRegisterHelpBook(const FSRef *appBundleRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern OSStatus AHRegisterHelpBookWithURL(const CFURLRef applicationURL) API_AVAILABLE(macos(10.6));

#ifdef __cplusplus
}
#endif
