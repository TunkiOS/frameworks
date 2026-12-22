#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>
#include <CoreFoundation/CFData.h>
#include <Security/SecBase.h>
#include <Security/cssmapple.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) SecItemClass : FourCharCode;
typedef enum SecItemClass SecItemClass;

enum SecItemClass : FourCharCode {
    kSecInternetPasswordItemClass = 'inet',
    kSecGenericPasswordItemClass = 'genp',
    kSecAppleSharePasswordItemClass API_DEPRECATED("No longer supported.", macos(10.0, 10.9)) = 'ashp',
    kSecCertificateItemClass = 2147487744U,
    kSecPublicKeyItemClass = 15,
    kSecPrivateKeyItemClass = 16,
    kSecSymmetricKeyItemClass = 17
};
#else
typedef FourCharCode SecItemClass;

enum {
    kSecInternetPasswordItemClass = 'inet',
    kSecGenericPasswordItemClass = 'genp',
    kSecAppleSharePasswordItemClass API_DEPRECATED("No longer supported.", macos(10.0, 10.9)) = 'ashp',
    kSecCertificateItemClass = 2147487744U,
    kSecPublicKeyItemClass = 15,
    kSecPrivateKeyItemClass = 16,
    kSecSymmetricKeyItemClass = 17
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecItemAttr : FourCharCode;
typedef enum SecItemAttr SecItemAttr;

enum SecItemAttr : FourCharCode {
    kSecCreationDateItemAttr = 'cdat',
    kSecModDateItemAttr = 'mdat',
    kSecDescriptionItemAttr = 'desc',
    kSecCommentItemAttr = 'icmt',
    kSecCreatorItemAttr = 'crtr',
    kSecTypeItemAttr = 'type',
    kSecScriptCodeItemAttr = 'scrp',
    kSecLabelItemAttr = 'labl',
    kSecInvisibleItemAttr = 'invi',
    kSecNegativeItemAttr = 'nega',
    kSecCustomIconItemAttr = 'cusi',
    kSecAccountItemAttr = 'acct',
    kSecServiceItemAttr = 'svce',
    kSecGenericItemAttr = 'gena',
    kSecSecurityDomainItemAttr = 'sdmn',
    kSecServerItemAttr = 'srvr',
    kSecAuthenticationTypeItemAttr = 'atyp',
    kSecPortItemAttr = 'port',
    kSecPathItemAttr = 'path',
    kSecVolumeItemAttr = 'vlme',
    kSecAddressItemAttr = 'addr',
    kSecSignatureItemAttr = 'ssig',
    kSecProtocolItemAttr = 'ptcl',
    kSecCertificateType = 'ctyp',
    kSecCertificateEncoding = 'cenc',
    kSecCrlType = 'crtp',
    kSecCrlEncoding = 'crnc',
    kSecAlias = 'alis'
};
#else
typedef FourCharCode SecItemAttr;

enum {
    kSecCreationDateItemAttr = 'cdat',
    kSecModDateItemAttr = 'mdat',
    kSecDescriptionItemAttr = 'desc',
    kSecCommentItemAttr = 'icmt',
    kSecCreatorItemAttr = 'crtr',
    kSecTypeItemAttr = 'type',
    kSecScriptCodeItemAttr = 'scrp',
    kSecLabelItemAttr = 'labl',
    kSecInvisibleItemAttr = 'invi',
    kSecNegativeItemAttr = 'nega',
    kSecCustomIconItemAttr = 'cusi',
    kSecAccountItemAttr = 'acct',
    kSecServiceItemAttr = 'svce',
    kSecGenericItemAttr = 'gena',
    kSecSecurityDomainItemAttr = 'sdmn',
    kSecServerItemAttr = 'srvr',
    kSecAuthenticationTypeItemAttr = 'atyp',
    kSecPortItemAttr = 'port',
    kSecPathItemAttr = 'path',
    kSecVolumeItemAttr = 'vlme',
    kSecAddressItemAttr = 'addr',
    kSecSignatureItemAttr = 'ssig',
    kSecProtocolItemAttr = 'ptcl',
    kSecCertificateType = 'ctyp',
    kSecCertificateEncoding = 'cenc',
    kSecCrlType = 'crtp',
    kSecCrlEncoding = 'crnc',
    kSecAlias = 'alis'
};
#endif
typedef UInt8 SecAFPServerSignature[16];
typedef UInt8 SecPublicKeyHash[20];
CFTypeID SecKeychainItemGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemModifyAttributesAndData(SecKeychainItemRef _Nonnull itemRef, const SecKeychainAttributeList * _Nullable attrList, UInt32 length, const void * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemCreateFromContent(SecItemClass itemClass, SecKeychainAttributeList * _Nonnull attrList, UInt32 length, const void * _Nullable data, SecKeychainRef _Nullable keychainRef, SecAccessRef _Nullable initialAccess, __attribute__((cf_returns_retained)) SecKeychainItemRef _Nullable *itemRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemModifyContent(SecKeychainItemRef _Nonnull itemRef, const SecKeychainAttributeList * _Nullable attrList, UInt32 length, const void * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemCopyContent(SecKeychainItemRef _Nonnull itemRef, SecItemClass * _Nullable itemClass, SecKeychainAttributeList * _Nullable attrList, UInt32 * _Nullable length, void * _Nullable * _Nullable outData) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemFreeContent(SecKeychainAttributeList * _Nullable attrList, void * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemCopyAttributesAndData(SecKeychainItemRef _Nonnull itemRef, SecKeychainAttributeInfo * _Nullable info, SecItemClass * _Nullable itemClass, SecKeychainAttributeList * _Nullable * _Nullable attrList, UInt32 * _Nullable length, void * _Nullable * _Nullable outData) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemFreeAttributesAndData(SecKeychainAttributeList * _Nullable attrList, void * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemDelete(SecKeychainItemRef _Nonnull itemRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemCopyKeychain(SecKeychainItemRef _Nonnull itemRef, __attribute__((cf_returns_retained)) SecKeychainRef _Nullable *keychainRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemCreateCopy(SecKeychainItemRef _Nonnull itemRef, SecKeychainRef _Nullable destKeychainRef, SecAccessRef _Nullable initialAccess, __attribute__((cf_returns_retained)) SecKeychainItemRef _Nullable *itemCopy) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemCreatePersistentReference(SecKeychainItemRef _Nonnull itemRef, __attribute__((cf_returns_retained)) CFDataRef _Nullable *persistentItemRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemCopyFromPersistentReference(CFDataRef _Nonnull persistentItemRef, __attribute__((cf_returns_retained)) SecKeychainItemRef _Nullable *itemRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemGetDLDBHandle(SecKeychainItemRef _Nonnull keyItemRef, CSSM_DL_DB_HANDLE * _Nonnull dldbHandle) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemGetUniqueRecordID(SecKeychainItemRef _Nonnull itemRef, const CSSM_DB_UNIQUE_RECORD * _Nullable * _Nonnull uniqueRecordID) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemCopyAccess(SecKeychainItemRef _Nonnull itemRef, __attribute__((cf_returns_retained)) SecAccessRef _Nullable *access) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainItemSetAccess(SecKeychainItemRef _Nonnull itemRef, SecAccessRef _Nonnull access) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);

#ifdef __cplusplus
}
#endif
