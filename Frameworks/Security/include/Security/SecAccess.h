#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecBase.h>
#include <Security/cssmtype.h>
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFError.h>
#include <sys/types.h>
#include <unistd.h>

typedef UInt32 SecAccessOwnerType;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kSecUseOnlyUID = 1,
    kSecUseOnlyGID = 2,
    kSecHonorRoot = 256,
    kSecMatchBits = (kSecUseOnlyUID | kSecUseOnlyGID)
};
extern const CFStringRef kSecACLAuthorizationAny API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationLogin API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationGenKey API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationDelete API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationExportWrapped API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationExportClear API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationImportWrapped API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationImportClear API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationSign API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationEncrypt API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationDecrypt API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationMAC API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationDerive API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationKeychainCreate API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationKeychainDelete API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationKeychainItemRead API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationKeychainItemInsert API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationKeychainItemModify API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationKeychainItemDelete API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecACLAuthorizationChangeACL API_AVAILABLE(macos(10.13.4));
extern const CFStringRef kSecACLAuthorizationChangeOwner API_AVAILABLE(macos(10.13.4));
extern const CFStringRef kSecACLAuthorizationPartitionID API_AVAILABLE(macos(10.11));
extern const CFStringRef kSecACLAuthorizationIntegrity API_AVAILABLE(macos(10.11));
/// The Core Foundation type of such lists.
CFTypeID SecAccessGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Makes a list of programs that can use an item without the user being asked.
OSStatus SecAccessCreate(CFStringRef _Nonnull descriptor, CFArrayRef _Nullable trustedlist, __attribute__((cf_returns_retained)) SecAccessRef _Nullable *accessRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecAccessCreateFromOwnerAndACL(const CSSM_ACL_OWNER_PROTOTYPE * _Nonnull owner, uint32 aclCount, const CSSM_ACL_ENTRY_INFO * _Nonnull acls, __attribute__((cf_returns_retained)) SecAccessRef _Nullable *accessRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
SecAccessRef _Nullable SecAccessCreateWithOwnerAndACL(uid_t userId, gid_t groupId, SecAccessOwnerType ownerType, CFArrayRef _Nullable acls, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecAccessGetOwnerAndACL(SecAccessRef _Nonnull accessRef, CSSM_ACL_OWNER_PROTOTYPE_PTR _Nullable * _Nonnull owner, uint32 * _Nonnull aclCount, CSSM_ACL_ENTRY_INFO_PTR _Nullable * _Nonnull acls) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecAccessCopyOwnerAndACL(SecAccessRef _Nonnull accessRef, uid_t * _Nullable userId, gid_t * _Nullable groupId, SecAccessOwnerType * _Nullable ownerType, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *aclList) API_DEPRECATED("No longer supported.", macos(10.7, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecAccessCopyACLList(SecAccessRef _Nonnull accessRef, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *aclList) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecAccessCopySelectedACLList(SecAccessRef _Nonnull accessRef, CSSM_ACL_AUTHORIZATION_TAG action, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *aclList) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
CFArrayRef _Nullable SecAccessCopyMatchingACLList(SecAccessRef _Nonnull accessRef, CFTypeRef _Nonnull authorizationTag) API_DEPRECATED("No longer supported.", macos(10.7, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
