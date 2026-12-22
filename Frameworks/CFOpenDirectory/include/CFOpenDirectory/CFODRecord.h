#pragma once
#include <os/availability.h>
#include <CFOpenDirectory/CFOpenDirectory.h>

#ifdef __cplusplus
extern "C" {
#endif

extern CFTypeID ODRecordGetTypeID(void) API_AVAILABLE(macos(10.6));
extern bool ODRecordSetNodeCredentials(ODRecordRef record, CFStringRef username, CFStringRef password, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODRecordSetNodeCredentialsExtended(ODRecordRef record, ODRecordType recordType, ODAuthenticationType authType, CFArrayRef authItems, CFArrayRef *outAuthItems, ODContextRef *outContext, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODRecordSetNodeCredentialsUsingKerberosCache(ODRecordRef record, CFStringRef cacheName, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.6, 10.7));
extern CFDictionaryRef ODRecordCopyPasswordPolicy(CFAllocatorRef allocator, ODRecordRef record, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.6, 10.9));
extern bool ODRecordVerifyPassword(ODRecordRef record, CFStringRef password, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODRecordVerifyPasswordExtended(ODRecordRef record, ODAuthenticationType authType, CFArrayRef authItems, CFArrayRef *outAuthItems, ODContextRef *outContext, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODRecordChangePassword(ODRecordRef record, CFStringRef oldPassword, CFStringRef newPassword, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern CFStringRef ODRecordGetRecordType(ODRecordRef record) API_AVAILABLE(macos(10.6));
extern CFStringRef ODRecordGetRecordName(ODRecordRef record) API_AVAILABLE(macos(10.6));
extern CFArrayRef ODRecordCopyValues(ODRecordRef record, ODAttributeType attribute, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODRecordSetValue(ODRecordRef record, ODAttributeType attribute, CFTypeRef valueOrValues, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODRecordAddValue(ODRecordRef record, ODAttributeType attribute, CFTypeRef value, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODRecordRemoveValue(ODRecordRef record, ODAttributeType attribute, CFTypeRef value, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern CFDictionaryRef ODRecordCopyDetails(ODRecordRef record, CFArrayRef attributes, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODRecordSynchronize(ODRecordRef record, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODRecordDelete(ODRecordRef record, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODRecordAddMember(ODRecordRef group, ODRecordRef member, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODRecordRemoveMember(ODRecordRef group, ODRecordRef member, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODRecordContainsMember(ODRecordRef group, ODRecordRef member, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern CFDictionaryRef ODRecordCopyPolicies(ODRecordRef record, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
extern CFDictionaryRef ODRecordCopyEffectivePolicies(ODRecordRef record, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
extern CFDictionaryRef ODRecordCopySupportedPolicies(ODRecordRef record, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
extern bool ODRecordSetPolicies(ODRecordRef record, CFDictionaryRef policies, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
extern bool ODRecordSetPolicy(ODRecordRef record, ODPolicyType policy, CFTypeRef value, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
extern bool ODRecordRemovePolicy(ODRecordRef record, ODPolicyType policy, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
extern bool ODRecordAddAccountPolicy(ODRecordRef record, CFDictionaryRef policy, ODPolicyCategoryType category, CFErrorRef *error) API_AVAILABLE(macos(10.10));
extern bool ODRecordRemoveAccountPolicy(ODRecordRef record, CFDictionaryRef policy, ODPolicyCategoryType category, CFErrorRef *error) API_AVAILABLE(macos(10.10));
extern bool ODRecordSetAccountPolicies(ODRecordRef record, CFDictionaryRef policies, CFErrorRef *error) API_AVAILABLE(macos(10.10));
__attribute__((cf_returns_retained)) extern CFDictionaryRef ODRecordCopyAccountPolicies(ODRecordRef record, CFErrorRef *error) API_AVAILABLE(macos(10.10));
extern bool ODRecordAuthenticationAllowed(ODRecordRef record, CFErrorRef *error) API_AVAILABLE(macos(10.10));
extern bool ODRecordPasswordChangeAllowed(ODRecordRef record, CFStringRef newPassword, CFErrorRef *error) API_AVAILABLE(macos(10.10));
extern bool ODRecordWillPasswordExpire(ODRecordRef record, uint64_t willExpireIn) API_AVAILABLE(macos(10.10));
extern bool ODRecordWillAuthenticationsExpire(ODRecordRef record, uint64_t willExpireIn) API_AVAILABLE(macos(10.10));
extern int64_t ODRecordSecondsUntilPasswordExpires(ODRecordRef record) API_AVAILABLE(macos(10.10));
extern int64_t ODRecordSecondsUntilAuthenticationsExpire(ODRecordRef record) API_AVAILABLE(macos(10.10));

#ifdef __cplusplus
}
#endif
