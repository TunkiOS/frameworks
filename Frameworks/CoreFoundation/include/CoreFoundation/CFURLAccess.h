#pragma once
#include <os/availability.h>

#define __COREFOUNDATION_CFURLACCESS__ 1

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFError.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFURL.h>

#ifdef __cplusplus
extern "C" {
#endif

extern Boolean CFURLCreateDataAndPropertiesFromResource(CFAllocatorRef alloc, CFURLRef url, CFDataRef *resourceData, CFDictionaryRef *properties, CFArrayRef desiredProperties, SInt32 *errorCode) API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern Boolean CFURLWriteDataAndPropertiesToResource(CFURLRef url, CFDataRef dataToWrite, CFDictionaryRef propertiesToWrite, SInt32 *errorCode) API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern Boolean CFURLDestroyResource(CFURLRef url, SInt32 *errorCode) API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFTypeRef CFURLCreatePropertyFromResource(CFAllocatorRef alloc, CFURLRef url, CFStringRef property, SInt32 *errorCode) API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFURLError : CFIndex;
typedef enum CFURLError CFURLError;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0)) CFURLError : CFIndex {
    kCFURLUnknownError = -10L,
    kCFURLUnknownSchemeError = -11L,
    kCFURLResourceNotFoundError = -12L,
    kCFURLResourceAccessViolationError = -13L,
    kCFURLRemoteHostUnavailableError = -14L,
    kCFURLImproperArgumentsError = -15L,
    kCFURLUnknownPropertyKeyError = -16L,
    kCFURLPropertyKeyUnavailableError = -17L,
    kCFURLTimeoutError = -18L
};
#else
typedef CFIndex CFURLError;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0)) {
    kCFURLUnknownError = -10L,
    kCFURLUnknownSchemeError = -11L,
    kCFURLResourceNotFoundError = -12L,
    kCFURLResourceAccessViolationError = -13L,
    kCFURLRemoteHostUnavailableError = -14L,
    kCFURLImproperArgumentsError = -15L,
    kCFURLUnknownPropertyKeyError = -16L,
    kCFURLPropertyKeyUnavailableError = -17L,
    kCFURLTimeoutError = -18L
};
#endif
extern const CFStringRef kCFURLFileExists API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern const CFStringRef kCFURLFileDirectoryContents API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern const CFStringRef kCFURLFileLength API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern const CFStringRef kCFURLFileLastModificationTime API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern const CFStringRef kCFURLFilePOSIXMode API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern const CFStringRef kCFURLFileOwnerID API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern const CFStringRef kCFURLHTTPStatusCode API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern const CFStringRef kCFURLHTTPStatusLine API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0));

#ifdef __cplusplus
}
#endif
