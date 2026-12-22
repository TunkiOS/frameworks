#pragma once
#include <os/availability.h>
#include <OSServices/CSIdentityBase.h>
#include <OSServices/CSIdentityAuthority.h>
#include <Security/SecBase.h>
#include <Security/Security.h>
#include <Security/Authorization.h>
#include <Availability.h>
#include <ConditionalMacros.h>
#include <sys/types.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __CSIdentity;
typedef struct __CSIdentity *CSIdentityRef;
struct __CSIdentityQuery;
typedef struct __CSIdentityQuery *CSIdentityQueryRef;
extern const CFStringRef kCSIdentityGeneratePosixName API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);

enum {
    kCSIdentityClassUser = 1,
    kCSIdentityClassGroup = 2
};
typedef CFIndex CSIdentityClass;

enum {
    kCSIdentityFlagNone = 0,
    kCSIdentityFlagHidden = 1
};
typedef CFOptionFlags CSIdentityFlags;
extern CFTypeID CSIdentityGetTypeID(void) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));
extern CSIdentityRef CSIdentityCreate(CFAllocatorRef allocator, CSIdentityClass identityClass, CFStringRef fullName, CFStringRef posixName, CSIdentityFlags flags, CSIdentityAuthorityRef authority) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CSIdentityRef CSIdentityCreateCopy(CFAllocatorRef allocator, CSIdentityRef identity) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));
extern CSIdentityClass CSIdentityGetClass(CSIdentityRef identity) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));
extern CSIdentityAuthorityRef CSIdentityGetAuthority(CSIdentityRef identity) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));
extern CFUUIDRef CSIdentityGetUUID(CSIdentityRef identity) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef CSIdentityGetFullName(CSIdentityRef identity) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));
extern id_t CSIdentityGetPosixID(CSIdentityRef identity) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef CSIdentityGetPosixName(CSIdentityRef identity) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));
extern CFStringRef CSIdentityGetEmailAddress(CSIdentityRef identity) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFURLRef CSIdentityGetImageURL(CSIdentityRef identity) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFDataRef CSIdentityGetImageData(CSIdentityRef identity) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef CSIdentityGetImageDataType(CSIdentityRef identity) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef CSIdentityGetAliases(CSIdentityRef identity) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean CSIdentityIsMemberOfGroup(CSIdentityRef identity, CSIdentityRef group) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean CSIdentityIsHidden(CSIdentityRef identity) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFDataRef CSIdentityCreatePersistentReference(CFAllocatorRef allocator, CSIdentityRef identity) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));
extern Boolean CSIdentityIsEnabled(CSIdentityRef user) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean CSIdentityAuthenticateUsingPassword(CSIdentityRef user, CFStringRef password) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern SecCertificateRef CSIdentityGetCertificate(CSIdentityRef user) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CSIdentityQueryRef CSIdentityCreateGroupMembershipQuery(CFAllocatorRef allocator, CSIdentityRef group) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void CSIdentitySetFullName(CSIdentityRef identity, CFStringRef fullName) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void CSIdentitySetEmailAddress(CSIdentityRef identity, CFStringRef emailAddress) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void CSIdentitySetImageURL(CSIdentityRef identity, CFURLRef url) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void CSIdentitySetImageData(CSIdentityRef identity, CFDataRef imageData, CFStringRef imageDataType) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void CSIdentityAddAlias(CSIdentityRef identity, CFStringRef alias) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void CSIdentityRemoveAlias(CSIdentityRef identity, CFStringRef alias) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void CSIdentityAddMember(CSIdentityRef group, CSIdentityRef member) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void CSIdentityRemoveMember(CSIdentityRef group, CSIdentityRef member) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void CSIdentitySetIsEnabled(CSIdentityRef user, Boolean isEnabled) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void CSIdentitySetPassword(CSIdentityRef user, CFStringRef password) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void CSIdentitySetCertificate(CSIdentityRef user, SecCertificateRef certificate) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void CSIdentityDelete(CSIdentityRef identity) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean CSIdentityCommit(CSIdentityRef identity, AuthorizationRef authorization, CFErrorRef *error) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);

enum {
    kCSIdentityCommitCompleted = 1
};
typedef void (*CSIdentityStatusUpdatedCallback)(CSIdentityRef, CFIndex, CFErrorRef, void *);

#pragma pack(push, 2)
struct CSIdentityClientContext {
    CFIndex version;
    void *info;
    CFAllocatorRetainCallBack retain;
    CFAllocatorReleaseCallBack release;
    CFAllocatorCopyDescriptionCallBack copyDescription;
    CSIdentityStatusUpdatedCallback statusUpdated;
};
#pragma pack(pop)
typedef struct CSIdentityClientContext CSIdentityClientContext;
extern Boolean CSIdentityCommitAsynchronously(CSIdentityRef identity, const CSIdentityClientContext *clientContext, CFRunLoopRef runLoop, CFStringRef runLoopMode, AuthorizationRef authorization) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean CSIdentityIsCommitting(CSIdentityRef identity) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void CSIdentityRemoveClient(CSIdentityRef identity) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
