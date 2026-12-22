#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <sys/cdefs.h>
#include <xpc/xpc.h>
#include <CoreFoundation/CoreFoundation.h>
#include <ServiceManagement/SMErrors.h>
#include <ServiceManagement/SMAppService.h>
#include <Security/Authorization.h>
#include <ServiceManagement/SMLoginItem.h>

#define kSMRightBlessPrivilegedHelper "com.apple.ServiceManagement.blesshelper"
#define kSMRightModifySystemDaemons "com.apple.ServiceManagement.daemons.modify"

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.6)) __attribute__((visibility("default"))) extern const CFStringRef kSMDomainSystemLaunchd;
API_AVAILABLE(macos(10.6)) __attribute__((visibility("default"))) extern const CFStringRef kSMDomainUserLaunchd;
API_DEPRECATED("No longer supported.", macos(10.6, 10.10)) __attribute__((visibility("default"))) __attribute__((nonnull(2))) extern CFDictionaryRef SMJobCopyDictionary(CFStringRef domain, CFStringRef jobLabel);
API_DEPRECATED("No longer supported.", macos(10.6, 10.10)) __attribute__((visibility("default"))) extern CFArrayRef SMCopyAllJobDictionaries(CFStringRef domain);
API_DEPRECATED("No longer supported.", macos(10.6, 10.10)) __attribute__((visibility("default"))) __attribute__((nonnull(2))) extern Boolean SMJobSubmit(CFStringRef domain, CFDictionaryRef job, AuthorizationRef auth, CFErrorRef *outError);
API_DEPRECATED("No longer supported.", macos(10.6, 10.10)) __attribute__((visibility("default"))) __attribute__((nonnull(2))) extern Boolean SMJobRemove(CFStringRef domain, CFStringRef jobLabel, AuthorizationRef auth, Boolean wait, CFErrorRef *outError);
API_DEPRECATED("No longer supported.", macos(10.6, 13.0)) __attribute__((visibility("default"))) __attribute__((nonnull(2))) extern Boolean SMJobBless(CFStringRef domain, CFStringRef executableLabel, AuthorizationRef auth, CFErrorRef *outError);

#ifdef __cplusplus
}
#endif
