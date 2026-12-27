/* Errors: a code, the domain it is from, and a dictionary that describes it.
 * See "CFError" in Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_ERROR_H
#define _SYSROOT_CF_ERROR_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFDictionary.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(NSError) __CFError;
typedef struct __CFError *CFErrorRef;

/* Domains: errno's values, OSStatus's, the kernel's, and Cocoa's own. */
typedef CFStringRef CFErrorDomain CF_EXTENSIBLE_STRING_ENUM;
CF_EXPORT const CFErrorDomain kCFErrorDomainPOSIX;
CF_EXPORT const CFErrorDomain kCFErrorDomainOSStatus;
CF_EXPORT const CFErrorDomain kCFErrorDomainMach;
CF_EXPORT const CFErrorDomain kCFErrorDomainCocoa;

/* Keys of the dictionary. */
CF_EXPORT const CFStringRef kCFErrorLocalizedDescriptionKey;
CF_EXPORT const CFStringRef kCFErrorLocalizedFailureKey;
CF_EXPORT const CFStringRef kCFErrorLocalizedFailureReasonKey;
CF_EXPORT const CFStringRef kCFErrorLocalizedRecoverySuggestionKey;
CF_EXPORT const CFStringRef kCFErrorDescriptionKey;
CF_EXPORT const CFStringRef kCFErrorUnderlyingErrorKey;
CF_EXPORT const CFStringRef kCFErrorURLKey;
CF_EXPORT const CFStringRef kCFErrorFilePathKey;

CF_EXPORT CFTypeID CFErrorGetTypeID(void);
CF_EXPORT CFErrorRef CFErrorCreate(CFAllocatorRef allocator, CFErrorDomain domain, CFIndex code,
                                   CFDictionaryRef information);
CF_EXPORT CFErrorRef CFErrorCreateWithUserInfoKeysAndValues(CFAllocatorRef allocator, CFErrorDomain domain,
                                                            CFIndex code, const void *const *keys,
                                                            const void *const *values, CFIndex count);

CF_EXPORT CFErrorDomain CFErrorGetDomain(CFErrorRef error);
CF_EXPORT CFIndex CFErrorGetCode(CFErrorRef error);
CF_EXPORT CFDictionaryRef CFErrorCopyUserInfo(CFErrorRef error);
/* Text for a person: what happened, why, and what to do. */
CF_EXPORT CFStringRef CFErrorCopyDescription(CFErrorRef error);
CF_EXPORT CFStringRef CFErrorCopyFailureReason(CFErrorRef error);
CF_EXPORT CFStringRef CFErrorCopyRecoverySuggestion(CFErrorRef error);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
