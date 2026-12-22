// Placeholder bodies for what OSServices declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OSServices/OSServices.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OSServices: %s is not implemented\n", name);
    abort();
}

short BatteryCount(void) { Stop(__func__); }
CSIdentityAuthorityRef CSGetDefaultIdentityAuthority(void) { Stop(__func__); }
CSIdentityAuthorityRef CSGetLocalIdentityAuthority(void) { Stop(__func__); }
CSIdentityAuthorityRef CSGetManagedIdentityAuthority(void) { Stop(__func__); }
void CSIdentityAddAlias(CSIdentityRef identity, CFStringRef alias) { Stop(__func__); }
void CSIdentityAddMember(CSIdentityRef group, CSIdentityRef member) { Stop(__func__); }
Boolean CSIdentityAuthenticateUsingPassword(CSIdentityRef user, CFStringRef password) { Stop(__func__); }
CFStringRef CSIdentityAuthorityCopyLocalizedName(CSIdentityAuthorityRef authority) { Stop(__func__); }
CFTypeID CSIdentityAuthorityGetTypeID(void) { Stop(__func__); }
Boolean CSIdentityCommit(CSIdentityRef identity, AuthorizationRef authorization, CFErrorRef *error) { Stop(__func__); }
Boolean CSIdentityCommitAsynchronously(CSIdentityRef identity, const CSIdentityClientContext *clientContext, CFRunLoopRef runLoop, CFStringRef runLoopMode, AuthorizationRef authorization) { Stop(__func__); }
CSIdentityRef CSIdentityCreate(CFAllocatorRef allocator, CSIdentityClass identityClass, CFStringRef fullName, CFStringRef posixName, CSIdentityFlags flags, CSIdentityAuthorityRef authority) { Stop(__func__); }
CSIdentityRef CSIdentityCreateCopy(CFAllocatorRef allocator, CSIdentityRef identity) { Stop(__func__); }
CSIdentityQueryRef CSIdentityCreateGroupMembershipQuery(CFAllocatorRef allocator, CSIdentityRef group) { Stop(__func__); }
CFDataRef CSIdentityCreatePersistentReference(CFAllocatorRef allocator, CSIdentityRef identity) { Stop(__func__); }
void CSIdentityDelete(CSIdentityRef identity) { Stop(__func__); }
CFArrayRef CSIdentityGetAliases(CSIdentityRef identity) { Stop(__func__); }
CSIdentityAuthorityRef CSIdentityGetAuthority(CSIdentityRef identity) { Stop(__func__); }
SecCertificateRef CSIdentityGetCertificate(CSIdentityRef user) { Stop(__func__); }
CSIdentityClass CSIdentityGetClass(CSIdentityRef identity) { Stop(__func__); }
CFStringRef CSIdentityGetEmailAddress(CSIdentityRef identity) { Stop(__func__); }
CFStringRef CSIdentityGetFullName(CSIdentityRef identity) { Stop(__func__); }
CFDataRef CSIdentityGetImageData(CSIdentityRef identity) { Stop(__func__); }
CFStringRef CSIdentityGetImageDataType(CSIdentityRef identity) { Stop(__func__); }
CFURLRef CSIdentityGetImageURL(CSIdentityRef identity) { Stop(__func__); }
id_t CSIdentityGetPosixID(CSIdentityRef identity) { Stop(__func__); }
CFStringRef CSIdentityGetPosixName(CSIdentityRef identity) { Stop(__func__); }
CFTypeID CSIdentityGetTypeID(void) { Stop(__func__); }
CFUUIDRef CSIdentityGetUUID(CSIdentityRef identity) { Stop(__func__); }
Boolean CSIdentityIsCommitting(CSIdentityRef identity) { Stop(__func__); }
Boolean CSIdentityIsEnabled(CSIdentityRef user) { Stop(__func__); }
Boolean CSIdentityIsHidden(CSIdentityRef identity) { Stop(__func__); }
Boolean CSIdentityIsMemberOfGroup(CSIdentityRef identity, CSIdentityRef group) { Stop(__func__); }
CFArrayRef CSIdentityQueryCopyResults(CSIdentityQueryRef query) { Stop(__func__); }
CSIdentityQueryRef CSIdentityQueryCreate(CFAllocatorRef allocator, CSIdentityClass identityClass, CSIdentityAuthorityRef authority) { Stop(__func__); }
CSIdentityQueryRef CSIdentityQueryCreateForCurrentUser(CFAllocatorRef allocator) { Stop(__func__); }
CSIdentityQueryRef CSIdentityQueryCreateForName(CFAllocatorRef allocator, CFStringRef name, CSIdentityQueryStringComparisonMethod comparisonMethod, CSIdentityClass identityClass, CSIdentityAuthorityRef authority) { Stop(__func__); }
CSIdentityQueryRef CSIdentityQueryCreateForPersistentReference(CFAllocatorRef allocator, CFDataRef referenceData) { Stop(__func__); }
CSIdentityQueryRef CSIdentityQueryCreateForPosixID(CFAllocatorRef allocator, id_t posixID, CSIdentityClass identityClass, CSIdentityAuthorityRef authority) { Stop(__func__); }
CSIdentityQueryRef CSIdentityQueryCreateForUUID(CFAllocatorRef allocator, CFUUIDRef uuid, CSIdentityAuthorityRef authority) { Stop(__func__); }
Boolean CSIdentityQueryExecute(CSIdentityQueryRef query, CSIdentityQueryFlags flags, CFErrorRef *error) { Stop(__func__); }
Boolean CSIdentityQueryExecuteAsynchronously(CSIdentityQueryRef query, CSIdentityQueryFlags flags, const CSIdentityQueryClientContext *clientContext, CFRunLoopRef runLoop, CFStringRef runLoopMode) { Stop(__func__); }
CFTypeID CSIdentityQueryGetTypeID(void) { Stop(__func__); }
void CSIdentityQueryStop(CSIdentityQueryRef query) { Stop(__func__); }
void CSIdentityRemoveAlias(CSIdentityRef identity, CFStringRef alias) { Stop(__func__); }
void CSIdentityRemoveClient(CSIdentityRef identity) { Stop(__func__); }
void CSIdentityRemoveMember(CSIdentityRef group, CSIdentityRef member) { Stop(__func__); }
void CSIdentitySetCertificate(CSIdentityRef user, SecCertificateRef certificate) { Stop(__func__); }
void CSIdentitySetEmailAddress(CSIdentityRef identity, CFStringRef emailAddress) { Stop(__func__); }
void CSIdentitySetFullName(CSIdentityRef identity, CFStringRef fullName) { Stop(__func__); }
void CSIdentitySetImageData(CSIdentityRef identity, CFDataRef imageData, CFStringRef imageDataType) { Stop(__func__); }
void CSIdentitySetImageURL(CSIdentityRef identity, CFURLRef url) { Stop(__func__); }
void CSIdentitySetIsEnabled(CSIdentityRef user, Boolean isEnabled) { Stop(__func__); }
void CSIdentitySetPassword(CSIdentityRef user, CFStringRef password) { Stop(__func__); }
short CurrentProcessorSpeed(void) { Stop(__func__); }
void DisposeKCCallbackUPP(KCCallbackUPP userUPP) { Stop(__func__); }
void DisposeSleepQUPP(SleepQUPP userUPP) { Stop(__func__); }
long GetCPUSpeed(void) { Stop(__func__); }
OSStatus InvokeKCCallbackUPP(KCEvent keychainEvent, KCCallbackInfo *info, void *userContext, KCCallbackUPP userUPP) { Stop(__func__); }
long InvokeSleepQUPP(long message, SleepQRecPtr qRecPtr, SleepQUPP userUPP) { Stop(__func__); }
OSStatus KCAddCallback(KCCallbackUPP callbackProc, KCEventMask eventMask, void *userContext) { Stop(__func__); }
OSStatus KCCopyItem(KCItemRef item, KCRef destKeychain, KCItemRef *copy) { Stop(__func__); }
UInt16 KCCountKeychains(void) { Stop(__func__); }
OSStatus KCDeleteItem(KCItemRef item) { Stop(__func__); }
OSStatus KCFindAppleSharePassword(AFPServerSignature *serverSignature, ConstStringPtr serverAddress, ConstStringPtr serverName, ConstStringPtr volumeName, ConstStringPtr accountName, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) { Stop(__func__); }
OSStatus KCFindFirstItem(KCRef keychain, const KCAttributeList *attrList, KCSearchRef *search, KCItemRef *item) { Stop(__func__); }
OSStatus KCFindGenericPassword(ConstStringPtr serviceName, ConstStringPtr accountName, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) { Stop(__func__); }
OSStatus KCFindInternetPassword(ConstStringPtr serverName, ConstStringPtr securityDomain, ConstStringPtr accountName, UInt16 port, OSType protocol, OSType authType, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) { Stop(__func__); }
OSStatus KCFindInternetPasswordWithPath(ConstStringPtr serverName, ConstStringPtr securityDomain, ConstStringPtr accountName, ConstStringPtr path, UInt16 port, OSType protocol, OSType authType, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) { Stop(__func__); }
OSStatus KCFindNextItem(KCSearchRef search, KCItemRef *item) { Stop(__func__); }
OSStatus KCGetAttribute(KCItemRef item, KCAttribute *attr, UInt32 *actualLength) { Stop(__func__); }
OSStatus KCGetData(KCItemRef item, UInt32 maxLength, void *data, UInt32 *actualLength) { Stop(__func__); }
OSStatus KCGetDefaultKeychain(KCRef *keychain) { Stop(__func__); }
OSStatus KCGetIndKeychain(UInt16 index, KCRef *keychain) { Stop(__func__); }
OSStatus KCGetKeychain(KCItemRef item, KCRef *keychain) { Stop(__func__); }
OSStatus KCGetKeychainManagerVersion(UInt32 *returnVers) { Stop(__func__); }
OSStatus KCGetKeychainName(KCRef keychain, StringPtr keychainName) { Stop(__func__); }
OSStatus KCGetStatus(KCRef keychain, UInt32 *keychainStatus) { Stop(__func__); }
Boolean KCIsInteractionAllowed(void) { Stop(__func__); }
OSStatus KCLock(KCRef keychain) { Stop(__func__); }
OSStatus KCMakeAliasFromKCRef(KCRef keychain, AliasHandle *keychainAlias) { Stop(__func__); }
OSStatus KCMakeKCRefFromAlias(AliasHandle keychainAlias, KCRef *keychain) { Stop(__func__); }
OSStatus KCMakeKCRefFromFSRef(FSRef *keychainFSRef, KCRef *keychain) { Stop(__func__); }
OSStatus KCNewItem(KCItemClass itemClass, OSType itemCreator, UInt32 length, const void *data, KCItemRef *item) { Stop(__func__); }
OSStatus KCReleaseItem(KCItemRef *item) { Stop(__func__); }
OSStatus KCReleaseKeychain(KCRef *keychain) { Stop(__func__); }
OSStatus KCReleaseSearch(KCSearchRef *search) { Stop(__func__); }
OSStatus KCRemoveCallback(KCCallbackUPP callbackProc) { Stop(__func__); }
OSStatus KCSetAttribute(KCItemRef item, KCAttribute *attr) { Stop(__func__); }
OSStatus KCSetData(KCItemRef item, UInt32 length, const void *data) { Stop(__func__); }
OSStatus KCSetDefaultKeychain(KCRef keychain) { Stop(__func__); }
OSStatus KCSetInteractionAllowed(Boolean state) { Stop(__func__); }
OSStatus KCUpdateItem(KCItemRef item) { Stop(__func__); }
short MaximumProcessorSpeed(void) { Stop(__func__); }
short MinimumProcessorSpeed(void) { Stop(__func__); }
KCCallbackUPP NewKCCallbackUPP(KCCallbackProcPtr userRoutine) { Stop(__func__); }
SleepQUPP NewSleepQUPP(SleepQProcPtr userRoutine) { Stop(__func__); }
void SleepQInstall(SleepQRecPtr qRecPtr) { Stop(__func__); }
void SleepQRemove(SleepQRecPtr qRecPtr) { Stop(__func__); }
OSErr UpdateSystemActivity(UInt8 activity) { Stop(__func__); }
CFTypeID WSGetCFTypeIDFromWSTypeID(WSTypeID typeID) { Stop(__func__); }
WSTypeID WSGetWSTypeIDFromCFType(CFTypeRef ref) { Stop(__func__); }
void WSMethodInvocationAddDeserializationOverride(WSMethodInvocationRef invocation, CFStringRef typeNamespace, CFStringRef typeName, WSMethodInvocationDeserializationProcPtr deserializationProc, WSClientContext *context) { Stop(__func__); }
void WSMethodInvocationAddSerializationOverride(WSMethodInvocationRef invocation, CFTypeID objType, WSMethodInvocationSerializationProcPtr serializationProc, WSClientContext *context) { Stop(__func__); }
CFDictionaryRef WSMethodInvocationCopyParameters(WSMethodInvocationRef invocation, CFArrayRef *parameterOrder) { Stop(__func__); }
CFTypeRef WSMethodInvocationCopyProperty(WSMethodInvocationRef invocation, CFStringRef propertyName) { Stop(__func__); }
CFDataRef WSMethodInvocationCopySerialization(WSMethodInvocationRef invocation) { Stop(__func__); }
WSMethodInvocationRef WSMethodInvocationCreate(CFURLRef url, CFStringRef methodName, CFStringRef protocol) { Stop(__func__); }
WSMethodInvocationRef WSMethodInvocationCreateFromSerialization(CFDataRef contract) { Stop(__func__); }
CFTypeID WSMethodInvocationGetTypeID(void) { Stop(__func__); }
CFDictionaryRef WSMethodInvocationInvoke(WSMethodInvocationRef invocation) { Stop(__func__); }
void WSMethodInvocationScheduleWithRunLoop(WSMethodInvocationRef invocation, CFRunLoopRef runLoop, CFStringRef runLoopMode) { Stop(__func__); }
void WSMethodInvocationSetCallBack(WSMethodInvocationRef invocation, WSMethodInvocationCallBackProcPtr clientCB, WSClientContext *context) { Stop(__func__); }
void WSMethodInvocationSetParameters(WSMethodInvocationRef invocation, CFDictionaryRef parameters, CFArrayRef parameterOrder) { Stop(__func__); }
void WSMethodInvocationSetProperty(WSMethodInvocationRef invocation, CFStringRef propertyName, CFTypeRef propertyValue) { Stop(__func__); }
void WSMethodInvocationUnscheduleFromRunLoop(WSMethodInvocationRef invocation, CFRunLoopRef runLoop, CFStringRef runLoopMode) { Stop(__func__); }
Boolean WSMethodResultIsFault(CFDictionaryRef methodResult) { Stop(__func__); }
CFDataRef WSProtocolHandlerCopyFaultDocument(WSProtocolHandlerRef ref, CFDictionaryRef methodContext, CFDictionaryRef faultDict) { Stop(__func__); }
CFTypeRef WSProtocolHandlerCopyProperty(WSProtocolHandlerRef ref, CFStringRef propertyName) { Stop(__func__); }
CFDictionaryRef WSProtocolHandlerCopyReplyDictionary(WSProtocolHandlerRef ref, CFStringRef methodName, CFDataRef data) { Stop(__func__); }
CFDataRef WSProtocolHandlerCopyReplyDocument(WSProtocolHandlerRef ref, CFDictionaryRef methodContext, CFTypeRef resultValue) { Stop(__func__); }
CFDictionaryRef WSProtocolHandlerCopyRequestDictionary(WSProtocolHandlerRef ref, CFDataRef data) { Stop(__func__); }
CFDataRef WSProtocolHandlerCopyRequestDocument(WSProtocolHandlerRef ref, CFStringRef methodName, CFDictionaryRef methodParams, CFArrayRef methodParamOrder, CFDictionaryRef methodExtras) { Stop(__func__); }
WSProtocolHandlerRef WSProtocolHandlerCreate(CFAllocatorRef allocator, CFStringRef protocol) { Stop(__func__); }
CFTypeID WSProtocolHandlerGetTypeID(void) { Stop(__func__); }
void WSProtocolHandlerSetDeserializationOverride(WSProtocolHandlerRef protocol, CFStringRef typeNamespace, CFStringRef typeName, WSProtocolHandlerDeserializationProcPtr deserializationProc, WSClientContext *context) { Stop(__func__); }
void WSProtocolHandlerSetProperty(WSProtocolHandlerRef ref, CFStringRef propertyName, CFTypeRef propertyValue) { Stop(__func__); }
void WSProtocolHandlerSetSerializationOverride(WSProtocolHandlerRef protocol, CFTypeID objType, WSProtocolHandlerSerializationProcPtr serializationProc, WSClientContext *context) { Stop(__func__); }
OSStatus kcfindapplesharepassword(AFPServerSignature *serverSignature, const char *serverAddress, const char *serverName, const char *volumeName, const char *accountName, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) { Stop(__func__); }
OSStatus kcfindgenericpassword(const char *serviceName, const char *accountName, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) { Stop(__func__); }
OSStatus kcfindinternetpassword(const char *serverName, const char *securityDomain, const char *accountName, UInt16 port, OSType protocol, OSType authType, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) { Stop(__func__); }
OSStatus kcfindinternetpasswordwithpath(const char *serverName, const char *securityDomain, const char *accountName, const char *path, UInt16 port, OSType protocol, OSType authType, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) { Stop(__func__); }
OSStatus kcgetkeychainname(KCRef keychain, char *keychainName) { Stop(__func__); }
