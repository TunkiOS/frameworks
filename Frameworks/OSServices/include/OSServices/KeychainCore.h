#pragma once
#include <os/availability.h>
#include <Security/SecBase.h>
#include <Availability.h>

typedef SecKeychainRef KCRef;
typedef SecKeychainItemRef KCItemRef;
typedef SecKeychainSearchRef KCSearchRef;
typedef SecKeychainAttribute KCAttribute;
typedef SecKeychainAttributeList KCAttributeList;
typedef SecKeychainAttrType KCAttrType;
typedef SecKeychainStatus KCStatus;
typedef UInt16 KCEvent;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIdleKCEvent = 0,
    kLockKCEvent = 1,
    kUnlockKCEvent = 2,
    kAddKCEvent = 3,
    kDeleteKCEvent = 4,
    kUpdateKCEvent = 5,
    kPasswordChangedKCEvent = 6,
    kSystemKCEvent = 8,
    kDefaultChangedKCEvent = 9,
    kDataAccessKCEvent = 10,
    kKeychainListChangedKCEvent = 11
};
typedef UInt16 KCEventMask;

enum {
    kIdleKCEventMask = 1 << kIdleKCEvent,
    kLockKCEventMask = 1 << kLockKCEvent,
    kUnlockKCEventMask = 1 << kUnlockKCEvent,
    kAddKCEventMask = 1 << kAddKCEvent,
    kDeleteKCEventMask = 1 << kDeleteKCEvent,
    kUpdateKCEventMask = 1 << kUpdateKCEvent,
    kPasswordChangedKCEventMask = 1 << kPasswordChangedKCEvent,
    kSystemEventKCEventMask = 1 << kSystemKCEvent,
    kDefaultChangedKCEventMask = 1 << kDefaultChangedKCEvent,
    kDataAccessKCEventMask = 1 << kDataAccessKCEvent,
    kEveryKCEventMask = 65535
};
typedef UInt8 AFPServerSignature[16];
typedef UInt8 KCPublicKeyHash[20];

#pragma pack(push, 2)
struct KCCallbackInfo {
    UInt32 version;
    KCItemRef item;
    SInt32 processID[2];
    SInt32 event[4];
    KCRef keychain;
};
#pragma pack(pop)
typedef struct KCCallbackInfo KCCallbackInfo;

enum {
    kUnlockStateKCStatus = 1,
    kRdPermKCStatus = 2,
    kWrPermKCStatus = 4
};

enum {
    kCertificateKCItemClass = 'cert',
    kAppleSharePasswordKCItemClass = 'ashp',
    kInternetPasswordKCItemClass = 'inet',
    kGenericPasswordKCItemClass = 'genp'
};
typedef FourCharCode KCItemClass;

enum {
    kClassKCItemAttr = 'clas',
    kCreationDateKCItemAttr = 'cdat',
    kModDateKCItemAttr = 'mdat',
    kDescriptionKCItemAttr = 'desc',
    kCommentKCItemAttr = 'icmt',
    kCreatorKCItemAttr = 'crtr',
    kTypeKCItemAttr = 'type',
    kScriptCodeKCItemAttr = 'scrp',
    kLabelKCItemAttr = 'labl',
    kInvisibleKCItemAttr = 'invi',
    kNegativeKCItemAttr = 'nega',
    kCustomIconKCItemAttr = 'cusi',
    kAccountKCItemAttr = 'acct',
    kServiceKCItemAttr = 'svce',
    kGenericKCItemAttr = 'gena',
    kSecurityDomainKCItemAttr = 'sdmn',
    kServerKCItemAttr = 'srvr',
    kAuthTypeKCItemAttr = 'atyp',
    kPortKCItemAttr = 'port',
    kPathKCItemAttr = 'path',
    kVolumeKCItemAttr = 'vlme',
    kAddressKCItemAttr = 'addr',
    kSignatureKCItemAttr = 'ssig',
    kProtocolKCItemAttr = 'ptcl',
    kSubjectKCItemAttr = 'subj',
    kCommonNameKCItemAttr = 'cn  ',
    kIssuerKCItemAttr = 'issu',
    kSerialNumberKCItemAttr = 'snbr',
    kEMailKCItemAttr = 'mail',
    kPublicKeyHashKCItemAttr = 'hpky',
    kIssuerURLKCItemAttr = 'iurl',
    kEncryptKCItemAttr = 'encr',
    kDecryptKCItemAttr = 'decr',
    kSignKCItemAttr = 'sign',
    kVerifyKCItemAttr = 'veri',
    kWrapKCItemAttr = 'wrap',
    kUnwrapKCItemAttr = 'unwr',
    kStartDateKCItemAttr = 'sdat',
    kEndDateKCItemAttr = 'edat'
};
typedef FourCharCode KCItemAttr;

enum {
    kKCAuthTypeNTLM = 'ntlm',
    kKCAuthTypeMSN = 'msna',
    kKCAuthTypeDPA = 'dpaa',
    kKCAuthTypeRPA = 'rpaa',
    kKCAuthTypeHTTPDigest = 'httd',
    kKCAuthTypeDefault = 'dflt'
};
typedef FourCharCode KCAuthType;

enum {
    kKCProtocolTypeFTP = 'ftp ',
    kKCProtocolTypeFTPAccount = 'ftpa',
    kKCProtocolTypeHTTP = 'http',
    kKCProtocolTypeIRC = 'irc ',
    kKCProtocolTypeNNTP = 'nntp',
    kKCProtocolTypePOP3 = 'pop3',
    kKCProtocolTypeSMTP = 'smtp',
    kKCProtocolTypeSOCKS = 'sox ',
    kKCProtocolTypeIMAP = 'imap',
    kKCProtocolTypeLDAP = 'ldap',
    kKCProtocolTypeAppleTalk = 'atlk',
    kKCProtocolTypeAFP = 'afp ',
    kKCProtocolTypeTelnet = 'teln'
};
typedef FourCharCode KCProtocolType;
typedef UInt32 KCCertAddOptions;

enum {
    kSecOptionReserved = 255,
    kCertUsageShift = 8,
    kCertUsageSigningAdd = 1 << (kCertUsageShift + 0),
    kCertUsageSigningAskAndAdd = 1 << (kCertUsageShift + 1),
    kCertUsageVerifyAdd = 1 << (kCertUsageShift + 2),
    kCertUsageVerifyAskAndAdd = 1 << (kCertUsageShift + 3),
    kCertUsageEncryptAdd = 1 << (kCertUsageShift + 4),
    kCertUsageEncryptAskAndAdd = 1 << (kCertUsageShift + 5),
    kCertUsageDecryptAdd = 1 << (kCertUsageShift + 6),
    kCertUsageDecryptAskAndAdd = 1 << (kCertUsageShift + 7),
    kCertUsageKeyExchAdd = 1 << (kCertUsageShift + 8),
    kCertUsageKeyExchAskAndAdd = 1 << (kCertUsageShift + 9),
    kCertUsageRootAdd = 1 << (kCertUsageShift + 10),
    kCertUsageRootAskAndAdd = 1 << (kCertUsageShift + 11),
    kCertUsageSSLAdd = 1 << (kCertUsageShift + 12),
    kCertUsageSSLAskAndAdd = 1 << (kCertUsageShift + 13),
    kCertUsageAllAdd = 2147483392
};
typedef UInt16 KCVerifyStopOn;

enum {
    kPolicyKCStopOn = 0,
    kNoneKCStopOn = 1,
    kFirstPassKCStopOn = 2,
    kFirstFailKCStopOn = 3
};
typedef UInt32 KCCertSearchOptions;

enum {
    kCertSearchShift = 0,
    kCertSearchSigningIgnored = 0,
    kCertSearchSigningAllowed = 1 << (kCertSearchShift + 0),
    kCertSearchSigningDisallowed = 1 << (kCertSearchShift + 1),
    kCertSearchSigningMask = ((kCertSearchSigningAllowed) | (kCertSearchSigningDisallowed)),
    kCertSearchVerifyIgnored = 0,
    kCertSearchVerifyAllowed = 1 << (kCertSearchShift + 2),
    kCertSearchVerifyDisallowed = 1 << (kCertSearchShift + 3),
    kCertSearchVerifyMask = ((kCertSearchVerifyAllowed) | (kCertSearchVerifyDisallowed)),
    kCertSearchEncryptIgnored = 0,
    kCertSearchEncryptAllowed = 1 << (kCertSearchShift + 4),
    kCertSearchEncryptDisallowed = 1 << (kCertSearchShift + 5),
    kCertSearchEncryptMask = ((kCertSearchEncryptAllowed) | (kCertSearchEncryptDisallowed)),
    kCertSearchDecryptIgnored = 0,
    kCertSearchDecryptAllowed = 1 << (kCertSearchShift + 6),
    kCertSearchDecryptDisallowed = 1 << (kCertSearchShift + 7),
    kCertSearchDecryptMask = ((kCertSearchDecryptAllowed) | (kCertSearchDecryptDisallowed)),
    kCertSearchWrapIgnored = 0,
    kCertSearchWrapAllowed = 1 << (kCertSearchShift + 8),
    kCertSearchWrapDisallowed = 1 << (kCertSearchShift + 9),
    kCertSearchWrapMask = ((kCertSearchWrapAllowed) | (kCertSearchWrapDisallowed)),
    kCertSearchUnwrapIgnored = 0,
    kCertSearchUnwrapAllowed = 1 << (kCertSearchShift + 10),
    kCertSearchUnwrapDisallowed = 1 << (kCertSearchShift + 11),
    kCertSearchUnwrapMask = ((kCertSearchUnwrapAllowed) | (kCertSearchUnwrapDisallowed)),
    kCertSearchPrivKeyRequired = 1 << (kCertSearchShift + 12),
    kCertSearchAny = 0
};

enum {
    kAnyPort = 0
};

enum {
    kAnyProtocol = 0,
    kAnyAuthType = 0
};
extern OSStatus KCGetKeychainManagerVersion(UInt32 *returnVers) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCSetInteractionAllowed(Boolean state) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean KCIsInteractionAllowed(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCMakeKCRefFromFSRef(FSRef *keychainFSRef, KCRef *keychain) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCMakeKCRefFromAlias(AliasHandle keychainAlias, KCRef *keychain) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCMakeAliasFromKCRef(KCRef keychain, AliasHandle *keychainAlias) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCReleaseKeychain(KCRef *keychain) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCGetDefaultKeychain(KCRef *keychain) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCSetDefaultKeychain(KCRef keychain) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCGetStatus(KCRef keychain, UInt32 *keychainStatus) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCGetKeychain(KCItemRef item, KCRef *keychain) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCGetKeychainName(KCRef keychain, StringPtr keychainName) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern UInt16 KCCountKeychains(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCGetIndKeychain(UInt16 index, KCRef *keychain) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
typedef OSStatus (*KCCallbackProcPtr)(KCEvent, KCCallbackInfo *, void *);
typedef KCCallbackProcPtr KCCallbackUPP;
extern KCCallbackUPP NewKCCallbackUPP(KCCallbackProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern void DisposeKCCallbackUPP(KCCallbackUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus InvokeKCCallbackUPP(KCEvent keychainEvent, KCCallbackInfo *info, void *userContext, KCCallbackUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCFindAppleSharePassword(AFPServerSignature *serverSignature, ConstStringPtr serverAddress, ConstStringPtr serverName, ConstStringPtr volumeName, ConstStringPtr accountName, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCFindInternetPassword(ConstStringPtr serverName, ConstStringPtr securityDomain, ConstStringPtr accountName, UInt16 port, OSType protocol, OSType authType, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCFindInternetPasswordWithPath(ConstStringPtr serverName, ConstStringPtr securityDomain, ConstStringPtr accountName, ConstStringPtr path, UInt16 port, OSType protocol, OSType authType, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCFindGenericPassword(ConstStringPtr serviceName, ConstStringPtr accountName, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCAddCallback(KCCallbackUPP callbackProc, KCEventMask eventMask, void *userContext) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCRemoveCallback(KCCallbackUPP callbackProc) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCNewItem(KCItemClass itemClass, OSType itemCreator, UInt32 length, const void *data, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCSetAttribute(KCItemRef item, KCAttribute *attr) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCGetAttribute(KCItemRef item, KCAttribute *attr, UInt32 *actualLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCSetData(KCItemRef item, UInt32 length, const void *data) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCUpdateItem(KCItemRef item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCReleaseItem(KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCCopyItem(KCItemRef item, KCRef destKeychain, KCItemRef *copy) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCFindFirstItem(KCRef keychain, const KCAttributeList *attrList, KCSearchRef *search, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCFindNextItem(KCSearchRef search, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCReleaseSearch(KCSearchRef *search) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCDeleteItem(KCItemRef item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCGetData(KCItemRef item, UInt32 maxLength, void *data, UInt32 *actualLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus KCLock(KCRef keychain) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus kcgetkeychainname(KCRef keychain, char *keychainName) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus kcfindapplesharepassword(AFPServerSignature *serverSignature, const char *serverAddress, const char *serverName, const char *volumeName, const char *accountName, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus kcfindinternetpassword(const char *serverName, const char *securityDomain, const char *accountName, UInt16 port, OSType protocol, OSType authType, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus kcfindinternetpasswordwithpath(const char *serverName, const char *securityDomain, const char *accountName, const char *path, UInt16 port, OSType protocol, OSType authType, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus kcfindgenericpassword(const char *serviceName, const char *accountName, UInt32 maxLength, void *passwordData, UInt32 *actualLength, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
