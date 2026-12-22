#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

CFTypeRef IOURLCreatePropertyFromResource(CFAllocatorRef alloc, CFURLRef url, CFStringRef property, SInt32 *errorCode);
Boolean IOURLCreateDataAndPropertiesFromResource(CFAllocatorRef alloc, CFURLRef url, CFDataRef *resourceData, CFDictionaryRef *properties, CFArrayRef desiredProperties, SInt32 *errorCode);
Boolean IOURLWriteDataAndPropertiesToResource(CFURLRef url, CFDataRef dataToWrite, CFDictionaryRef propertiesToWrite, int32_t *errorCode);

#define kIOURLFileExists CFSTR("kIOURLFileExists")
#define kIOURLFileDirectoryContents CFSTR("kIOURLFileDirectoryContents")
#define kIOURLFileLength CFSTR("kIOURLFileLength")
#define kIOURLFileLastModificationTime CFSTR("kIOURLFileLastModificationTime")
#define kIOURLFilePOSIXMode CFSTR("kIOURLFilePOSIXMode")
#define kIOURLFileOwnerID CFSTR("kIOURLFileOwnerID")

typedef enum {
    kIOURLUnknownError = -10,
    kIOURLUnknownSchemeError = -11,
    kIOURLResourceNotFoundError = -12,
    kIOURLResourceAccessViolationError = -13,
    kIOURLRemoteHostUnavailableError = -14,
    kIOURLImproperArgumentsError = -15,
    kIOURLUnknownPropertyKeyError = -16,
    kIOURLPropertyKeyUnavailableError = -17,
    kIOURLTimeoutError = -18
} IOURLError;

#ifdef __cplusplus
}
#endif
