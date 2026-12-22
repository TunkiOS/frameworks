#pragma once
#include <os/availability.h>
#include <Security/SecBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <mach/message.h>
#include <sys/cdefs.h>
#include <Security/SecCode.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __SecTask;
typedef struct __SecTask *SecTaskRef;
CFTypeID SecTaskGetTypeID(void);
SecTaskRef _Nullable SecTaskCreateWithAuditToken(CFAllocatorRef _Nullable allocator, audit_token_t token);
SecTaskRef _Nullable SecTaskCreateFromSelf(CFAllocatorRef _Nullable allocator);
CFTypeRef _Nullable SecTaskCopyValueForEntitlement(SecTaskRef _Nonnull task, CFStringRef _Nonnull entitlement, CFErrorRef _Nullable * _Nullable error);
CFDictionaryRef _Nullable SecTaskCopyValuesForEntitlements(SecTaskRef _Nonnull task, CFArrayRef _Nonnull entitlements, CFErrorRef _Nullable * _Nullable error);
CFStringRef _Nullable SecTaskCopySigningIdentifier(SecTaskRef _Nonnull task, CFErrorRef _Nullable * _Nullable error);
uint32_t SecTaskGetCodeSignStatus(SecTaskRef _Nonnull task) API_AVAILABLE(ios(10.0), watchos(3.0), tvos(10.0), macCatalyst(11.0)) API_UNAVAILABLE(macos);

#ifdef __cplusplus
}
#endif
