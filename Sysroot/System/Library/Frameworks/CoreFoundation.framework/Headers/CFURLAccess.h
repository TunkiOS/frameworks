/* Reading, writing and deleting what a URL names. Deprecated in favor of
 * streams and of CFURL's resource properties. See "CFURL Access Utilities"
 * in Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_URLACCESS_H
#define _SYSROOT_CF_URLACCESS_H

#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFURL.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

/* The functions put one of these, or 0, where their last argument points. */
typedef CF_ENUM(CFIndex, CFURLError) {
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

CF_EXPORT Boolean CFURLCreateDataAndPropertiesFromResource(CFAllocatorRef allocator, CFURLRef url, CFDataRef *data,
                                                           CFDictionaryRef *properties, CFArrayRef wanted,
                                                           SInt32 *error);
CF_EXPORT CFTypeRef CFURLCreatePropertyFromResource(CFAllocatorRef allocator, CFURLRef url, CFStringRef property,
                                                    SInt32 *error);
CF_EXPORT Boolean CFURLWriteDataAndPropertiesToResource(CFURLRef url, CFDataRef data, CFDictionaryRef properties,
                                                        SInt32 *error);
CF_EXPORT Boolean CFURLDestroyResource(CFURLRef url, SInt32 *error);

/* Properties of files, and of answers over HTTP. */
CF_EXPORT const CFStringRef kCFURLFileExists;
CF_EXPORT const CFStringRef kCFURLFileDirectoryContents;
CF_EXPORT const CFStringRef kCFURLFileLength;
CF_EXPORT const CFStringRef kCFURLFileLastModificationTime;
CF_EXPORT const CFStringRef kCFURLFilePOSIXMode;
CF_EXPORT const CFStringRef kCFURLFileOwnerID;
CF_EXPORT const CFStringRef kCFURLHTTPStatusCode;
CF_EXPORT const CFStringRef kCFURLHTTPStatusLine;

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
