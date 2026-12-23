#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecBase.h>
#include <Security/cssmapple.h>
#include <CoreFoundation/CFArray.h>
#include <libkern/OSByteOrder.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kSecUnlockStateStatus = 1,
    kSecReadPermStatus = 2,
    kSecWritePermStatus = 4
};
#else

enum {
    kSecUnlockStateStatus = 1,
    kSecReadPermStatus = 2,
    kSecWritePermStatus = 4
};
#endif

#define SEC_KEYCHAIN_SETTINGS_VERS1 1

struct SecKeychainSettings {
    UInt32 version;
    Boolean lockOnSleep;
    Boolean useLockInterval;
    UInt32 lockInterval;
};
typedef struct SecKeychainSettings SecKeychainSettings;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecAuthenticationType : FourCharCode;
typedef enum SecAuthenticationType SecAuthenticationType;

enum SecAuthenticationType : FourCharCode {
    kSecAuthenticationTypeNTLM = ((__uint32_t)((((__uint32_t)('ntlm') & 4278190080U) >> 24) | (((__uint32_t)('ntlm') & 16711680U) >> 8) | (((__uint32_t)('ntlm') & 65280U) << 8) | (((__uint32_t)('ntlm') & 255U) << 24))),
    kSecAuthenticationTypeMSN = ((__uint32_t)((((__uint32_t)('msna') & 4278190080U) >> 24) | (((__uint32_t)('msna') & 16711680U) >> 8) | (((__uint32_t)('msna') & 65280U) << 8) | (((__uint32_t)('msna') & 255U) << 24))),
    kSecAuthenticationTypeDPA = ((__uint32_t)((((__uint32_t)('dpaa') & 4278190080U) >> 24) | (((__uint32_t)('dpaa') & 16711680U) >> 8) | (((__uint32_t)('dpaa') & 65280U) << 8) | (((__uint32_t)('dpaa') & 255U) << 24))),
    kSecAuthenticationTypeRPA = ((__uint32_t)((((__uint32_t)('rpaa') & 4278190080U) >> 24) | (((__uint32_t)('rpaa') & 16711680U) >> 8) | (((__uint32_t)('rpaa') & 65280U) << 8) | (((__uint32_t)('rpaa') & 255U) << 24))),
    kSecAuthenticationTypeHTTPBasic = ((__uint32_t)((((__uint32_t)('http') & 4278190080U) >> 24) | (((__uint32_t)('http') & 16711680U) >> 8) | (((__uint32_t)('http') & 65280U) << 8) | (((__uint32_t)('http') & 255U) << 24))),
    kSecAuthenticationTypeHTTPDigest = ((__uint32_t)((((__uint32_t)('httd') & 4278190080U) >> 24) | (((__uint32_t)('httd') & 16711680U) >> 8) | (((__uint32_t)('httd') & 65280U) << 8) | (((__uint32_t)('httd') & 255U) << 24))),
    kSecAuthenticationTypeHTMLForm = ((__uint32_t)((((__uint32_t)('form') & 4278190080U) >> 24) | (((__uint32_t)('form') & 16711680U) >> 8) | (((__uint32_t)('form') & 65280U) << 8) | (((__uint32_t)('form') & 255U) << 24))),
    kSecAuthenticationTypeDefault = ((__uint32_t)((((__uint32_t)('dflt') & 4278190080U) >> 24) | (((__uint32_t)('dflt') & 16711680U) >> 8) | (((__uint32_t)('dflt') & 65280U) << 8) | (((__uint32_t)('dflt') & 255U) << 24))),
    kSecAuthenticationTypeAny = ((__uint32_t)((((__uint32_t)(0) & 4278190080U) >> 24) | (((__uint32_t)(0) & 16711680U) >> 8) | (((__uint32_t)(0) & 65280U) << 8) | (((__uint32_t)(0) & 255U) << 24)))
};
#else
typedef FourCharCode SecAuthenticationType;

enum {
    kSecAuthenticationTypeNTLM = ((__uint32_t)((((__uint32_t)('ntlm') & 4278190080U) >> 24) | (((__uint32_t)('ntlm') & 16711680U) >> 8) | (((__uint32_t)('ntlm') & 65280U) << 8) | (((__uint32_t)('ntlm') & 255U) << 24))),
    kSecAuthenticationTypeMSN = ((__uint32_t)((((__uint32_t)('msna') & 4278190080U) >> 24) | (((__uint32_t)('msna') & 16711680U) >> 8) | (((__uint32_t)('msna') & 65280U) << 8) | (((__uint32_t)('msna') & 255U) << 24))),
    kSecAuthenticationTypeDPA = ((__uint32_t)((((__uint32_t)('dpaa') & 4278190080U) >> 24) | (((__uint32_t)('dpaa') & 16711680U) >> 8) | (((__uint32_t)('dpaa') & 65280U) << 8) | (((__uint32_t)('dpaa') & 255U) << 24))),
    kSecAuthenticationTypeRPA = ((__uint32_t)((((__uint32_t)('rpaa') & 4278190080U) >> 24) | (((__uint32_t)('rpaa') & 16711680U) >> 8) | (((__uint32_t)('rpaa') & 65280U) << 8) | (((__uint32_t)('rpaa') & 255U) << 24))),
    kSecAuthenticationTypeHTTPBasic = ((__uint32_t)((((__uint32_t)('http') & 4278190080U) >> 24) | (((__uint32_t)('http') & 16711680U) >> 8) | (((__uint32_t)('http') & 65280U) << 8) | (((__uint32_t)('http') & 255U) << 24))),
    kSecAuthenticationTypeHTTPDigest = ((__uint32_t)((((__uint32_t)('httd') & 4278190080U) >> 24) | (((__uint32_t)('httd') & 16711680U) >> 8) | (((__uint32_t)('httd') & 65280U) << 8) | (((__uint32_t)('httd') & 255U) << 24))),
    kSecAuthenticationTypeHTMLForm = ((__uint32_t)((((__uint32_t)('form') & 4278190080U) >> 24) | (((__uint32_t)('form') & 16711680U) >> 8) | (((__uint32_t)('form') & 65280U) << 8) | (((__uint32_t)('form') & 255U) << 24))),
    kSecAuthenticationTypeDefault = ((__uint32_t)((((__uint32_t)('dflt') & 4278190080U) >> 24) | (((__uint32_t)('dflt') & 16711680U) >> 8) | (((__uint32_t)('dflt') & 65280U) << 8) | (((__uint32_t)('dflt') & 255U) << 24))),
    kSecAuthenticationTypeAny = ((__uint32_t)((((__uint32_t)(0) & 4278190080U) >> 24) | (((__uint32_t)(0) & 16711680U) >> 8) | (((__uint32_t)(0) & 65280U) << 8) | (((__uint32_t)(0) & 255U) << 24)))
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecProtocolType : FourCharCode;
typedef enum SecProtocolType SecProtocolType;

enum SecProtocolType : FourCharCode {
    kSecProtocolTypeFTP = 'ftp ',
    kSecProtocolTypeFTPAccount = 'ftpa',
    kSecProtocolTypeHTTP = 'http',
    kSecProtocolTypeIRC = 'irc ',
    kSecProtocolTypeNNTP = 'nntp',
    kSecProtocolTypePOP3 = 'pop3',
    kSecProtocolTypeSMTP = 'smtp',
    kSecProtocolTypeSOCKS = 'sox ',
    kSecProtocolTypeIMAP = 'imap',
    kSecProtocolTypeLDAP = 'ldap',
    kSecProtocolTypeAppleTalk = 'atlk',
    kSecProtocolTypeAFP = 'afp ',
    kSecProtocolTypeTelnet = 'teln',
    kSecProtocolTypeSSH = 'ssh ',
    kSecProtocolTypeFTPS = 'ftps',
    kSecProtocolTypeHTTPS = 'htps',
    kSecProtocolTypeHTTPProxy = 'htpx',
    kSecProtocolTypeHTTPSProxy = 'htsx',
    kSecProtocolTypeFTPProxy = 'ftpx',
    kSecProtocolTypeCIFS = 'cifs',
    kSecProtocolTypeSMB = 'smb ',
    kSecProtocolTypeRTSP = 'rtsp',
    kSecProtocolTypeRTSPProxy = 'rtsx',
    kSecProtocolTypeDAAP = 'daap',
    kSecProtocolTypeEPPC = 'eppc',
    kSecProtocolTypeIPP = 'ipp ',
    kSecProtocolTypeNNTPS = 'ntps',
    kSecProtocolTypeLDAPS = 'ldps',
    kSecProtocolTypeTelnetS = 'tels',
    kSecProtocolTypeIMAPS = 'imps',
    kSecProtocolTypeIRCS = 'ircs',
    kSecProtocolTypePOP3S = 'pops',
    kSecProtocolTypeCVSpserver = 'cvsp',
    kSecProtocolTypeSVN = 'svn ',
    kSecProtocolTypeAny = 0
};
#else
typedef FourCharCode SecProtocolType;

enum {
    kSecProtocolTypeFTP = 'ftp ',
    kSecProtocolTypeFTPAccount = 'ftpa',
    kSecProtocolTypeHTTP = 'http',
    kSecProtocolTypeIRC = 'irc ',
    kSecProtocolTypeNNTP = 'nntp',
    kSecProtocolTypePOP3 = 'pop3',
    kSecProtocolTypeSMTP = 'smtp',
    kSecProtocolTypeSOCKS = 'sox ',
    kSecProtocolTypeIMAP = 'imap',
    kSecProtocolTypeLDAP = 'ldap',
    kSecProtocolTypeAppleTalk = 'atlk',
    kSecProtocolTypeAFP = 'afp ',
    kSecProtocolTypeTelnet = 'teln',
    kSecProtocolTypeSSH = 'ssh ',
    kSecProtocolTypeFTPS = 'ftps',
    kSecProtocolTypeHTTPS = 'htps',
    kSecProtocolTypeHTTPProxy = 'htpx',
    kSecProtocolTypeHTTPSProxy = 'htsx',
    kSecProtocolTypeFTPProxy = 'ftpx',
    kSecProtocolTypeCIFS = 'cifs',
    kSecProtocolTypeSMB = 'smb ',
    kSecProtocolTypeRTSP = 'rtsp',
    kSecProtocolTypeRTSPProxy = 'rtsx',
    kSecProtocolTypeDAAP = 'daap',
    kSecProtocolTypeEPPC = 'eppc',
    kSecProtocolTypeIPP = 'ipp ',
    kSecProtocolTypeNNTPS = 'ntps',
    kSecProtocolTypeLDAPS = 'ldps',
    kSecProtocolTypeTelnetS = 'tels',
    kSecProtocolTypeIMAPS = 'imps',
    kSecProtocolTypeIRCS = 'ircs',
    kSecProtocolTypePOP3S = 'pops',
    kSecProtocolTypeCVSpserver = 'cvsp',
    kSecProtocolTypeSVN = 'svn ',
    kSecProtocolTypeAny = 0
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecKeychainEvent : UInt32;
typedef enum SecKeychainEvent SecKeychainEvent;

enum SecKeychainEvent : UInt32 {
    kSecLockEvent = 1,
    kSecUnlockEvent = 2,
    kSecAddEvent = 3,
    kSecDeleteEvent = 4,
    kSecUpdateEvent = 5,
    kSecPasswordChangedEvent = 6,
    kSecDefaultChangedEvent = 9,
    kSecDataAccessEvent API_DEPRECATED("No longer supported.", macos(10.10, 10.15)) = 10,
    kSecKeychainListChangedEvent = 11,
    kSecTrustSettingsChangedEvent = 12
};
#else
typedef UInt32 SecKeychainEvent;

enum {
    kSecLockEvent = 1,
    kSecUnlockEvent = 2,
    kSecAddEvent = 3,
    kSecDeleteEvent = 4,
    kSecUpdateEvent = 5,
    kSecPasswordChangedEvent = 6,
    kSecDefaultChangedEvent = 9,
    kSecDataAccessEvent API_DEPRECATED("No longer supported.", macos(10.10, 10.15)) = 10,
    kSecKeychainListChangedEvent = 11,
    kSecTrustSettingsChangedEvent = 12
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecKeychainEventMask : UInt32;
typedef enum SecKeychainEventMask SecKeychainEventMask;

enum SecKeychainEventMask : UInt32 {
    kSecLockEventMask = 1 << kSecLockEvent,
    kSecUnlockEventMask = 1 << kSecUnlockEvent,
    kSecAddEventMask = 1 << kSecAddEvent,
    kSecDeleteEventMask = 1 << kSecDeleteEvent,
    kSecUpdateEventMask = 1 << kSecUpdateEvent,
    kSecPasswordChangedEventMask = 1 << kSecPasswordChangedEvent,
    kSecDefaultChangedEventMask = 1 << kSecDefaultChangedEvent,
    kSecDataAccessEventMask API_DEPRECATED("No longer supported.", macos(10.10, 10.15)) = 1 << kSecDataAccessEvent,
    kSecKeychainListChangedMask = 1 << kSecKeychainListChangedEvent,
    kSecTrustSettingsChangedEventMask = 1 << kSecTrustSettingsChangedEvent,
    kSecEveryEventMask = 4294967295U
};
#else
typedef UInt32 SecKeychainEventMask;

enum {
    kSecLockEventMask = 1 << kSecLockEvent,
    kSecUnlockEventMask = 1 << kSecUnlockEvent,
    kSecAddEventMask = 1 << kSecAddEvent,
    kSecDeleteEventMask = 1 << kSecDeleteEvent,
    kSecUpdateEventMask = 1 << kSecUpdateEvent,
    kSecPasswordChangedEventMask = 1 << kSecPasswordChangedEvent,
    kSecDefaultChangedEventMask = 1 << kSecDefaultChangedEvent,
    kSecDataAccessEventMask API_DEPRECATED("No longer supported.", macos(10.10, 10.15)) = 1 << kSecDataAccessEvent,
    kSecKeychainListChangedMask = 1 << kSecKeychainListChangedEvent,
    kSecTrustSettingsChangedEventMask = 1 << kSecTrustSettingsChangedEvent,
    kSecEveryEventMask = 4294967295U
};
#endif

struct API_UNAVAILABLE(ios, watchos, tvos, macCatalyst) SecKeychainCallbackInfo {
    UInt32 version;
    SecKeychainItemRef _Nonnull item;
    SecKeychainRef _Nonnull keychain;
    pid_t pid;
};
typedef struct SecKeychainCallbackInfo SecKeychainCallbackInfo API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// The Core Foundation type of keychains.
CFTypeID SecKeychainGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainGetVersion(UInt32 * _Nonnull returnVers) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Gives a keychain for a path. Nothing can be done with one other than the default.
OSStatus SecKeychainOpen(const char * _Nonnull pathName, __attribute__((cf_returns_retained)) SecKeychainRef _Nullable *keychain) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainCreate(const char * _Nonnull pathName, UInt32 passwordLength, const void * _Nullable password, Boolean promptUser, SecAccessRef _Nullable initialAccess, __attribute__((cf_returns_retained)) SecKeychainRef _Nullable *keychain) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainDelete(SecKeychainRef _Nullable keychainOrArray) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainSetSettings(SecKeychainRef _Nullable keychain, const SecKeychainSettings * _Nonnull newSettings) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainCopySettings(SecKeychainRef _Nullable keychain, SecKeychainSettings * _Nonnull outSettings) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainUnlock(SecKeychainRef _Nullable keychain, UInt32 passwordLength, const void * _Nullable password, Boolean usePassword) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainLock(SecKeychainRef _Nullable keychain) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainLockAll(void) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Gives the default keychain, which is the only one.
OSStatus SecKeychainCopyDefault(__attribute__((cf_returns_retained)) SecKeychainRef _Nullable *keychain) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Accepts the default keychain, which can't be another.
OSStatus SecKeychainSetDefault(SecKeychainRef _Nullable keychain) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Gives the keychains that are searched: the default one.
OSStatus SecKeychainCopySearchList(__attribute__((cf_returns_retained)) CFArrayRef _Nullable *searchList) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainSetSearchList(CFArrayRef _Nonnull searchList) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecPreferencesDomain : int;
typedef enum SecPreferencesDomain SecPreferencesDomain;

enum SecPreferencesDomain : int {
    kSecPreferencesDomainUser,
    kSecPreferencesDomainSystem,
    kSecPreferencesDomainCommon,
    kSecPreferencesDomainDynamic
};
#else
typedef int SecPreferencesDomain;

enum {
    kSecPreferencesDomainUser,
    kSecPreferencesDomainSystem,
    kSecPreferencesDomainCommon,
    kSecPreferencesDomainDynamic
};
#endif
OSStatus SecKeychainCopyDomainDefault(SecPreferencesDomain domain, __attribute__((cf_returns_retained)) SecKeychainRef _Nullable *keychain) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainSetDomainDefault(SecPreferencesDomain domain, SecKeychainRef _Nullable keychain) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainCopyDomainSearchList(SecPreferencesDomain domain, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *searchList) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainSetDomainSearchList(SecPreferencesDomain domain, CFArrayRef _Nonnull searchList) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainSetPreferenceDomain(SecPreferencesDomain domain) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainGetPreferenceDomain(SecPreferencesDomain * _Nonnull domain) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Gives what can be done with a keychain. The default one is always unlocked.
OSStatus SecKeychainGetStatus(SecKeychainRef _Nullable keychain, SecKeychainStatus * _Nonnull keychainStatus) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Gives the path of a keychain's file.
OSStatus SecKeychainGetPath(SecKeychainRef _Nullable keychain, UInt32 * _Nonnull ioPathLength, char * _Nonnull pathName) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainAttributeInfoForItemID(SecKeychainRef _Nullable keychain, UInt32 itemID, SecKeychainAttributeInfo * _Nullable * _Nonnull info) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainFreeAttributeInfo(SecKeychainAttributeInfo * _Nonnull info) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
typedef OSStatus (*SecKeychainCallback)(SecKeychainEvent, SecKeychainCallbackInfo * _Nonnull, void * _Nullable) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Takes a function for events, which are not reported here.
OSStatus SecKeychainAddCallback(SecKeychainCallback _Nonnull callbackFunction, SecKeychainEventMask eventMask, void * _Nullable userContext) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Forgets a function that SecKeychainAddCallback took.
OSStatus SecKeychainRemoveCallback(SecKeychainCallback _Nonnull callbackFunction) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Adds a password for a server and account.
OSStatus SecKeychainAddInternetPassword(SecKeychainRef _Nullable keychain, UInt32 serverNameLength, const char * _Nullable serverName, UInt32 securityDomainLength, const char * _Nullable securityDomain, UInt32 accountNameLength, const char * _Nullable accountName, UInt32 pathLength, const char * _Nullable path, UInt16 port, SecProtocolType protocol, SecAuthenticationType authenticationType, UInt32 passwordLength, const void * _Nonnull passwordData, __attribute__((cf_returns_retained)) SecKeychainItemRef _Nullable *itemRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Finds a password by its server and account. The caller frees the data with SecKeychainItemFreeContent.
OSStatus SecKeychainFindInternetPassword(CFTypeRef _Nullable keychainOrArray, UInt32 serverNameLength, const char * _Nullable serverName, UInt32 securityDomainLength, const char * _Nullable securityDomain, UInt32 accountNameLength, const char * _Nullable accountName, UInt32 pathLength, const char * _Nullable path, UInt16 port, SecProtocolType protocol, SecAuthenticationType authenticationType, UInt32 * _Nullable passwordLength, void * _Nullable * _Nullable passwordData, __attribute__((cf_returns_retained)) SecKeychainItemRef _Nullable *itemRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Adds a password for a service and account.
OSStatus SecKeychainAddGenericPassword(SecKeychainRef _Nullable keychain, UInt32 serviceNameLength, const char * _Nullable serviceName, UInt32 accountNameLength, const char * _Nullable accountName, UInt32 passwordLength, const void * _Nonnull passwordData, __attribute__((cf_returns_retained)) SecKeychainItemRef _Nullable *itemRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Finds a password by its service and account. The caller frees the data with SecKeychainItemFreeContent.
OSStatus SecKeychainFindGenericPassword(CFTypeRef _Nullable keychainOrArray, UInt32 serviceNameLength, const char * _Nullable serviceName, UInt32 accountNameLength, const char * _Nullable accountName, UInt32 * _Nullable passwordLength, void * _Nullable * _Nullable passwordData, __attribute__((cf_returns_retained)) SecKeychainItemRef _Nullable *itemRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Sets whether the user may be asked, which never happens here.
OSStatus SecKeychainSetUserInteractionAllowed(Boolean state) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Tells whether the user may be asked.
OSStatus SecKeychainGetUserInteractionAllowed(Boolean * _Nonnull state) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainGetCSPHandle(SecKeychainRef _Nullable keychain, CSSM_CSP_HANDLE * _Nonnull cspHandle) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
OSStatus SecKeychainGetDLDBHandle(SecKeychainRef _Nullable keychain, CSSM_DL_DB_HANDLE * _Nonnull dldbHandle) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
OSStatus SecKeychainCopyAccess(SecKeychainRef _Nullable keychain, __attribute__((cf_returns_retained)) SecAccessRef _Nullable *access) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainSetAccess(SecKeychainRef _Nullable keychain, SecAccessRef _Nonnull access) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
