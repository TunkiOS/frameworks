// Placeholder bodies for what CFOpenDirectory declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CFOpenDirectory/CFOpenDirectory.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CFOpenDirectory: %s is not implemented\n", name);
    abort();
}

CFTypeID ODContextGetTypeID(void) { Stop(__func__); }
bool ODNodeAddAccountPolicy(ODNodeRef node, CFDictionaryRef policy, ODPolicyCategoryType category, CFErrorRef *error) { Stop(__func__); }
CFDictionaryRef ODNodeCopyAccountPolicies(ODNodeRef node, CFErrorRef *error) { Stop(__func__); }
CFDictionaryRef ODNodeCopyDetails(ODNodeRef node, CFArrayRef keys, CFErrorRef *error) { Stop(__func__); }
CFDictionaryRef ODNodeCopyPolicies(ODNodeRef node, CFErrorRef *error) { Stop(__func__); }
ODRecordRef ODNodeCopyRecord(ODNodeRef node, ODRecordType recordType, CFStringRef recordName, CFTypeRef attributes, CFErrorRef *error) { Stop(__func__); }
CFArrayRef ODNodeCopySubnodeNames(ODNodeRef node, CFErrorRef *error) { Stop(__func__); }
CFArrayRef ODNodeCopySupportedAttributes(ODNodeRef node, ODRecordType recordType, CFErrorRef *error) { Stop(__func__); }
CFDictionaryRef ODNodeCopySupportedPolicies(ODNodeRef node, CFErrorRef *error) { Stop(__func__); }
CFArrayRef ODNodeCopySupportedRecordTypes(ODNodeRef node, CFErrorRef *error) { Stop(__func__); }
CFArrayRef ODNodeCopyUnreachableSubnodeNames(ODNodeRef node, CFErrorRef *error) { Stop(__func__); }
ODNodeRef ODNodeCreateCopy(CFAllocatorRef allocator, ODNodeRef node, CFErrorRef *error) { Stop(__func__); }
ODRecordRef ODNodeCreateRecord(ODNodeRef node, ODRecordType recordType, CFStringRef recordName, CFDictionaryRef attributeDict, CFErrorRef *error) { Stop(__func__); }
ODNodeRef ODNodeCreateWithName(CFAllocatorRef allocator, ODSessionRef session, CFStringRef nodeName, CFErrorRef *error) { Stop(__func__); }
ODNodeRef ODNodeCreateWithNodeType(CFAllocatorRef allocator, ODSessionRef session, ODNodeType nodeType, CFErrorRef *error) { Stop(__func__); }
CFDataRef ODNodeCustomCall(ODNodeRef node, CFIndex customCode, CFDataRef data, CFErrorRef *error) { Stop(__func__); }
CFTypeRef ODNodeCustomFunction(ODNodeRef node, CFStringRef function, CFTypeRef payload, CFErrorRef *error) { Stop(__func__); }
CFStringRef ODNodeGetName(ODNodeRef node) { Stop(__func__); }
CFTypeID ODNodeGetTypeID(void) { Stop(__func__); }
bool ODNodePasswordContentCheck(ODNodeRef node, CFStringRef password, CFStringRef recordName, CFErrorRef *error) { Stop(__func__); }
bool ODNodeRemoveAccountPolicy(ODNodeRef node, CFDictionaryRef policy, ODPolicyCategoryType category, CFErrorRef *error) { Stop(__func__); }
bool ODNodeRemovePolicy(ODNodeRef node, ODPolicyType policyType, CFErrorRef *error) { Stop(__func__); }
bool ODNodeSetAccountPolicies(ODNodeRef node, CFDictionaryRef policies, CFErrorRef *error) { Stop(__func__); }
bool ODNodeSetCredentials(ODNodeRef node, ODRecordType recordType, CFStringRef recordName, CFStringRef password, CFErrorRef *error) { Stop(__func__); }
bool ODNodeSetCredentialsExtended(ODNodeRef node, ODRecordType recordType, ODAuthenticationType authType, CFArrayRef authItems, CFArrayRef *outAuthItems, ODContextRef *outContext, CFErrorRef *error) { Stop(__func__); }
bool ODNodeSetCredentialsUsingKerberosCache(ODNodeRef node, CFStringRef cacheName, CFErrorRef *error) { Stop(__func__); }
bool ODNodeSetPolicies(ODNodeRef node, CFDictionaryRef policies, CFErrorRef *error) { Stop(__func__); }
bool ODNodeSetPolicy(ODNodeRef node, ODPolicyType policyType, CFTypeRef value, CFErrorRef *error) { Stop(__func__); }
CFArrayRef ODQueryCopyResults(ODQueryRef query, bool allowPartialResults, CFErrorRef *error) { Stop(__func__); }
ODQueryRef ODQueryCreateWithNode(CFAllocatorRef allocator, ODNodeRef node, CFTypeRef recordTypeOrList, ODAttributeType attribute, ODMatchType matchType, CFTypeRef queryValueOrList, CFTypeRef returnAttributeOrList, CFIndex maxResults, CFErrorRef *error) { Stop(__func__); }
ODQueryRef ODQueryCreateWithNodeType(CFAllocatorRef allocator, ODNodeType nodeType, CFTypeRef recordTypeOrList, ODAttributeType attribute, ODMatchType matchType, CFTypeRef queryValueOrList, CFTypeRef returnAttributeOrList, CFIndex maxResults, CFErrorRef *error) { Stop(__func__); }
CFTypeID ODQueryGetTypeID(void) { Stop(__func__); }
void ODQueryScheduleWithRunLoop(ODQueryRef query, CFRunLoopRef runLoop, CFStringRef runLoopMode) { Stop(__func__); }
void ODQuerySetCallback(ODQueryRef query, ODQueryCallback callback, void *userInfo) { Stop(__func__); }
void ODQuerySetDispatchQueue(ODQueryRef query, dispatch_queue_t queue) { Stop(__func__); }
void ODQuerySynchronize(ODQueryRef query) { Stop(__func__); }
void ODQueryUnscheduleFromRunLoop(ODQueryRef query, CFRunLoopRef runLoop, CFStringRef runLoopMode) { Stop(__func__); }
bool ODRecordAddAccountPolicy(ODRecordRef record, CFDictionaryRef policy, ODPolicyCategoryType category, CFErrorRef *error) { Stop(__func__); }
bool ODRecordAddMember(ODRecordRef group, ODRecordRef member, CFErrorRef *error) { Stop(__func__); }
bool ODRecordAddValue(ODRecordRef record, ODAttributeType attribute, CFTypeRef value, CFErrorRef *error) { Stop(__func__); }
bool ODRecordAuthenticationAllowed(ODRecordRef record, CFErrorRef *error) { Stop(__func__); }
bool ODRecordChangePassword(ODRecordRef record, CFStringRef oldPassword, CFStringRef newPassword, CFErrorRef *error) { Stop(__func__); }
bool ODRecordContainsMember(ODRecordRef group, ODRecordRef member, CFErrorRef *error) { Stop(__func__); }
CFDictionaryRef ODRecordCopyAccountPolicies(ODRecordRef record, CFErrorRef *error) { Stop(__func__); }
CFDictionaryRef ODRecordCopyDetails(ODRecordRef record, CFArrayRef attributes, CFErrorRef *error) { Stop(__func__); }
CFDictionaryRef ODRecordCopyEffectivePolicies(ODRecordRef record, CFErrorRef *error) { Stop(__func__); }
CFDictionaryRef ODRecordCopyPasswordPolicy(CFAllocatorRef allocator, ODRecordRef record, CFErrorRef *error) { Stop(__func__); }
CFDictionaryRef ODRecordCopyPolicies(ODRecordRef record, CFErrorRef *error) { Stop(__func__); }
CFDictionaryRef ODRecordCopySupportedPolicies(ODRecordRef record, CFErrorRef *error) { Stop(__func__); }
CFArrayRef ODRecordCopyValues(ODRecordRef record, ODAttributeType attribute, CFErrorRef *error) { Stop(__func__); }
bool ODRecordDelete(ODRecordRef record, CFErrorRef *error) { Stop(__func__); }
CFStringRef ODRecordGetRecordName(ODRecordRef record) { Stop(__func__); }
CFStringRef ODRecordGetRecordType(ODRecordRef record) { Stop(__func__); }
CFTypeID ODRecordGetTypeID(void) { Stop(__func__); }
bool ODRecordPasswordChangeAllowed(ODRecordRef record, CFStringRef newPassword, CFErrorRef *error) { Stop(__func__); }
bool ODRecordRemoveAccountPolicy(ODRecordRef record, CFDictionaryRef policy, ODPolicyCategoryType category, CFErrorRef *error) { Stop(__func__); }
bool ODRecordRemoveMember(ODRecordRef group, ODRecordRef member, CFErrorRef *error) { Stop(__func__); }
bool ODRecordRemovePolicy(ODRecordRef record, ODPolicyType policy, CFErrorRef *error) { Stop(__func__); }
bool ODRecordRemoveValue(ODRecordRef record, ODAttributeType attribute, CFTypeRef value, CFErrorRef *error) { Stop(__func__); }
int64_t ODRecordSecondsUntilAuthenticationsExpire(ODRecordRef record) { Stop(__func__); }
int64_t ODRecordSecondsUntilPasswordExpires(ODRecordRef record) { Stop(__func__); }
bool ODRecordSetAccountPolicies(ODRecordRef record, CFDictionaryRef policies, CFErrorRef *error) { Stop(__func__); }
bool ODRecordSetNodeCredentials(ODRecordRef record, CFStringRef username, CFStringRef password, CFErrorRef *error) { Stop(__func__); }
bool ODRecordSetNodeCredentialsExtended(ODRecordRef record, ODRecordType recordType, ODAuthenticationType authType, CFArrayRef authItems, CFArrayRef *outAuthItems, ODContextRef *outContext, CFErrorRef *error) { Stop(__func__); }
bool ODRecordSetNodeCredentialsUsingKerberosCache(ODRecordRef record, CFStringRef cacheName, CFErrorRef *error) { Stop(__func__); }
bool ODRecordSetPolicies(ODRecordRef record, CFDictionaryRef policies, CFErrorRef *error) { Stop(__func__); }
bool ODRecordSetPolicy(ODRecordRef record, ODPolicyType policy, CFTypeRef value, CFErrorRef *error) { Stop(__func__); }
bool ODRecordSetValue(ODRecordRef record, ODAttributeType attribute, CFTypeRef valueOrValues, CFErrorRef *error) { Stop(__func__); }
bool ODRecordSynchronize(ODRecordRef record, CFErrorRef *error) { Stop(__func__); }
bool ODRecordVerifyPassword(ODRecordRef record, CFStringRef password, CFErrorRef *error) { Stop(__func__); }
bool ODRecordVerifyPasswordExtended(ODRecordRef record, ODAuthenticationType authType, CFArrayRef authItems, CFArrayRef *outAuthItems, ODContextRef *outContext, CFErrorRef *error) { Stop(__func__); }
bool ODRecordWillAuthenticationsExpire(ODRecordRef record, uint64_t willExpireIn) { Stop(__func__); }
bool ODRecordWillPasswordExpire(ODRecordRef record, uint64_t willExpireIn) { Stop(__func__); }
CFArrayRef ODSessionCopyNodeNames(CFAllocatorRef allocator, ODSessionRef session, CFErrorRef *error) { Stop(__func__); }
ODSessionRef ODSessionCreate(CFAllocatorRef allocator, CFDictionaryRef options, CFErrorRef *error) { Stop(__func__); }
CFTypeID ODSessionGetTypeID(void) { Stop(__func__); }
