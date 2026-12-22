#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>

#define __COREFOUNDATION_CFURLENUMERATOR__ 1

#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFError.h>
#include <CoreFoundation/CFURL.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge_mutable(id))) __CFURLEnumerator;
typedef const struct __CFURLEnumerator *CFURLEnumeratorRef;
extern CFTypeID CFURLEnumeratorGetTypeID(void) API_AVAILABLE(macos(10.6), ios(4.0), watchos(2.0), tvos(9.0));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CFURLEnumeratorOptions : CFOptionFlags;
typedef enum CFURLEnumeratorOptions CFURLEnumeratorOptions;

enum CFURLEnumeratorOptions : CFOptionFlags {
    kCFURLEnumeratorDefaultBehavior = 0,
    kCFURLEnumeratorDescendRecursively = 1UL << 0,
    kCFURLEnumeratorSkipInvisibles = 1UL << 1,
    kCFURLEnumeratorGenerateFileReferenceURLs = 1UL << 2,
    kCFURLEnumeratorSkipPackageContents = 1UL << 3,
    kCFURLEnumeratorIncludeDirectoriesPreOrder = 1UL << 4,
    kCFURLEnumeratorIncludeDirectoriesPostOrder = 1UL << 5,
    kCFURLEnumeratorGenerateRelativePathURLs API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) = 1UL << 6
};
#else
typedef CFOptionFlags CFURLEnumeratorOptions;

enum {
    kCFURLEnumeratorDefaultBehavior = 0,
    kCFURLEnumeratorDescendRecursively = 1UL << 0,
    kCFURLEnumeratorSkipInvisibles = 1UL << 1,
    kCFURLEnumeratorGenerateFileReferenceURLs = 1UL << 2,
    kCFURLEnumeratorSkipPackageContents = 1UL << 3,
    kCFURLEnumeratorIncludeDirectoriesPreOrder = 1UL << 4,
    kCFURLEnumeratorIncludeDirectoriesPostOrder = 1UL << 5,
    kCFURLEnumeratorGenerateRelativePathURLs API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) = 1UL << 6
};
#endif
extern CFURLEnumeratorRef CFURLEnumeratorCreateForDirectoryURL(CFAllocatorRef alloc, CFURLRef directoryURL, CFURLEnumeratorOptions option, CFArrayRef propertyKeys) API_AVAILABLE(macos(10.6), ios(4.0), watchos(2.0), tvos(9.0));
extern CFURLEnumeratorRef CFURLEnumeratorCreateForMountedVolumes(CFAllocatorRef alloc, CFURLEnumeratorOptions option, CFArrayRef propertyKeys) API_AVAILABLE(macos(10.6), ios(4.0), watchos(2.0), tvos(9.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFURLEnumeratorResult : CFIndex;
typedef enum CFURLEnumeratorResult CFURLEnumeratorResult;

enum CFURLEnumeratorResult : CFIndex {
    kCFURLEnumeratorSuccess = 1,
    kCFURLEnumeratorEnd = 2,
    kCFURLEnumeratorError = 3,
    kCFURLEnumeratorDirectoryPostOrderSuccess = 4
};
#else
typedef CFIndex CFURLEnumeratorResult;

enum {
    kCFURLEnumeratorSuccess = 1,
    kCFURLEnumeratorEnd = 2,
    kCFURLEnumeratorError = 3,
    kCFURLEnumeratorDirectoryPostOrderSuccess = 4
};
#endif
extern CFURLEnumeratorResult CFURLEnumeratorGetNextURL(CFURLEnumeratorRef enumerator, CFURLRef *url, CFErrorRef *error) API_AVAILABLE(macos(10.6), ios(4.0), watchos(2.0), tvos(9.0));
extern void CFURLEnumeratorSkipDescendents(CFURLEnumeratorRef enumerator) API_AVAILABLE(macos(10.6), ios(4.0), watchos(2.0), tvos(9.0));
extern CFIndex CFURLEnumeratorGetDescendentLevel(CFURLEnumeratorRef enumerator) API_AVAILABLE(macos(10.6), ios(4.0), watchos(2.0), tvos(9.0));
extern Boolean CFURLEnumeratorGetSourceDidChange(CFURLEnumeratorRef enumerator) API_DEPRECATED("No longer supported.", macos(10.6, 10.7), ios(4.0, 5.0), watchos(2.0, 2.0), tvos(9.0, 9.0));

#ifdef __cplusplus
}
#endif
