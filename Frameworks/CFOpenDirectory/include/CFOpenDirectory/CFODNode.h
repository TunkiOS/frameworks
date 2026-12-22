#pragma once
#include <os/availability.h>

#define __OPENDIRECTORY_CFODNODE__ 1

#include <CFOpenDirectory/CFOpenDirectory.h>

#ifdef __cplusplus
extern "C" {
#endif

extern CFTypeID ODNodeGetTypeID(void) API_AVAILABLE(macos(10.6));
extern ODNodeRef ODNodeCreateWithNodeType(CFAllocatorRef allocator, ODSessionRef session, ODNodeType nodeType, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern ODNodeRef ODNodeCreateWithName(CFAllocatorRef allocator, ODSessionRef session, CFStringRef nodeName, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern ODNodeRef ODNodeCreateCopy(CFAllocatorRef allocator, ODNodeRef node, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern CFArrayRef ODNodeCopySubnodeNames(ODNodeRef node, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern CFArrayRef ODNodeCopyUnreachableSubnodeNames(ODNodeRef node, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern CFStringRef ODNodeGetName(ODNodeRef node) API_AVAILABLE(macos(10.6));
extern CFDictionaryRef ODNodeCopyDetails(ODNodeRef node, CFArrayRef keys, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern CFArrayRef ODNodeCopySupportedRecordTypes(ODNodeRef node, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern CFArrayRef ODNodeCopySupportedAttributes(ODNodeRef node, ODRecordType recordType, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODNodeSetCredentials(ODNodeRef node, ODRecordType recordType, CFStringRef recordName, CFStringRef password, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODNodeSetCredentialsExtended(ODNodeRef node, ODRecordType recordType, ODAuthenticationType authType, CFArrayRef authItems, CFArrayRef *outAuthItems, ODContextRef *outContext, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern bool ODNodeSetCredentialsUsingKerberosCache(ODNodeRef node, CFStringRef cacheName, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.6, 10.7));
extern ODRecordRef ODNodeCreateRecord(ODNodeRef node, ODRecordType recordType, CFStringRef recordName, CFDictionaryRef attributeDict, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern ODRecordRef ODNodeCopyRecord(ODNodeRef node, ODRecordType recordType, CFStringRef recordName, CFTypeRef attributes, CFErrorRef *error) API_AVAILABLE(macos(10.6));
__attribute__((cf_returns_retained)) extern CFDataRef ODNodeCustomCall(ODNodeRef node, CFIndex customCode, CFDataRef data, CFErrorRef *error) API_AVAILABLE(macos(10.6));
__attribute__((cf_returns_retained)) extern CFTypeRef ODNodeCustomFunction(ODNodeRef node, CFStringRef function, CFTypeRef payload, CFErrorRef *error) API_AVAILABLE(macos(10.9));
extern CFDictionaryRef ODNodeCopyPolicies(ODNodeRef node, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
extern CFDictionaryRef ODNodeCopySupportedPolicies(ODNodeRef node, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
extern bool ODNodeSetPolicies(ODNodeRef node, CFDictionaryRef policies, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
extern bool ODNodeSetPolicy(ODNodeRef node, ODPolicyType policyType, CFTypeRef value, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
extern bool ODNodeRemovePolicy(ODNodeRef node, ODPolicyType policyType, CFErrorRef *error) API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
extern bool ODNodeAddAccountPolicy(ODNodeRef node, CFDictionaryRef policy, ODPolicyCategoryType category, CFErrorRef *error) API_AVAILABLE(macos(10.10));
extern bool ODNodeRemoveAccountPolicy(ODNodeRef node, CFDictionaryRef policy, ODPolicyCategoryType category, CFErrorRef *error) API_AVAILABLE(macos(10.10));
extern bool ODNodeSetAccountPolicies(ODNodeRef node, CFDictionaryRef policies, CFErrorRef *error) API_AVAILABLE(macos(10.10));
__attribute__((cf_returns_retained)) extern CFDictionaryRef ODNodeCopyAccountPolicies(ODNodeRef node, CFErrorRef *error) API_AVAILABLE(macos(10.10));
extern bool ODNodePasswordContentCheck(ODNodeRef node, CFStringRef password, CFStringRef recordName, CFErrorRef *error) API_AVAILABLE(macos(10.10));

#ifdef __cplusplus
}
#endif
