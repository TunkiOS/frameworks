#pragma once
#include <os/availability.h>
#include <Security/SecBase.h>
#include <CoreFoundation/CFNumber.h>
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFDictionary.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef _Nonnull kSecClass API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecClassInternetPassword API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecClassGenericPassword API_AVAILABLE(macos(10.7), ios(2.0));
extern const CFStringRef _Nonnull kSecClassCertificate API_AVAILABLE(macos(10.7), ios(2.0));
extern const CFStringRef _Nonnull kSecClassKey API_AVAILABLE(macos(10.7), ios(2.0));
extern const CFStringRef _Nonnull kSecClassIdentity API_AVAILABLE(macos(10.7), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrAccessible API_AVAILABLE(macos(10.9), ios(4.0));
extern const CFStringRef _Nonnull kSecAttrAccess API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrAccessControl API_AVAILABLE(macos(10.10), ios(8.0));
extern const CFStringRef _Nonnull kSecAttrAccessGroup API_AVAILABLE(macos(10.9), ios(3.0));
extern const CFStringRef _Nonnull kSecAttrSynchronizable API_AVAILABLE(macos(10.9), ios(7.0));
extern const CFStringRef _Nonnull kSecAttrSynchronizableAny API_AVAILABLE(macos(10.9), ios(7.0));
extern const CFStringRef _Nonnull kSecAttrCreationDate API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrModificationDate API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrDescription API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrComment API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrCreator API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrType API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrLabel API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrIsInvisible API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrIsNegative API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrAccount API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrService API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrGeneric API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrSecurityDomain API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrServer API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocol API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrAuthenticationType API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrPort API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrPath API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrSubject API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrIssuer API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrSerialNumber API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrSubjectKeyID API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrPublicKeyHash API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrCertificateType API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrCertificateEncoding API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrKeyClass API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrApplicationLabel API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrIsPermanent API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrIsSensitive API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrIsExtractable API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrApplicationTag API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrKeyType API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrPRF API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrSalt API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrRounds API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrKeySizeInBits API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrEffectiveKeySize API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrCanEncrypt API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrCanDecrypt API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrCanDerive API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrCanSign API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrCanVerify API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrCanWrap API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrCanUnwrap API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrSyncViewHint API_AVAILABLE(macos(10.11), ios(9.0));
extern const CFStringRef _Nonnull kSecAttrTokenID API_AVAILABLE(macos(10.12), ios(9.0));
extern const CFStringRef _Nonnull kSecAttrPersistantReference API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const CFStringRef _Nonnull kSecAttrPersistentReference API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const CFStringRef _Nonnull kSecAttrAccessibleWhenUnlocked API_AVAILABLE(macos(10.9), ios(4.0));
extern const CFStringRef _Nonnull kSecAttrAccessibleAfterFirstUnlock API_AVAILABLE(macos(10.9), ios(4.0));
extern const CFStringRef _Nonnull kSecAttrAccessibleAlways API_DEPRECATED("No longer supported.", macos(10.9, 10.14), ios(4.0, 12.0));
extern const CFStringRef _Nonnull kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly API_AVAILABLE(macos(10.10), ios(8.0));
extern const CFStringRef _Nonnull kSecAttrAccessibleWhenUnlockedThisDeviceOnly API_AVAILABLE(macos(10.9), ios(4.0));
extern const CFStringRef _Nonnull kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly API_AVAILABLE(macos(10.9), ios(4.0));
extern const CFStringRef _Nonnull kSecAttrAccessibleAlwaysThisDeviceOnly API_DEPRECATED("No longer supported.", macos(10.9, 10.14), ios(4.0, 12.0));
extern const CFStringRef _Nonnull kSecAttrProtocolFTP API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolFTPAccount API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolHTTP API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolIRC API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolNNTP API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolPOP3 API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolSMTP API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolSOCKS API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolIMAP API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolLDAP API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolAppleTalk API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolAFP API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolTelnet API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolSSH API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolFTPS API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolHTTPS API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolHTTPProxy API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolHTTPSProxy API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolFTPProxy API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolSMB API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolRTSP API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolRTSPProxy API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolDAAP API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolEPPC API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolIPP API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolNNTPS API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolLDAPS API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolTelnetS API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolIMAPS API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolIRCS API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrProtocolPOP3S API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrAuthenticationTypeNTLM API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrAuthenticationTypeMSN API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrAuthenticationTypeDPA API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrAuthenticationTypeRPA API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrAuthenticationTypeHTTPBasic API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrAuthenticationTypeHTTPDigest API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrAuthenticationTypeHTMLForm API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrAuthenticationTypeDefault API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrKeyClassPublic API_AVAILABLE(macos(10.7), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrKeyClassPrivate API_AVAILABLE(macos(10.7), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrKeyClassSymmetric API_AVAILABLE(macos(10.7), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrKeyTypeRSA API_AVAILABLE(macos(10.7), ios(2.0));
extern const CFStringRef _Nonnull kSecAttrKeyTypeDSA API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrKeyTypeAES API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrKeyTypeDES API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrKeyType3DES API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrKeyTypeRC4 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrKeyTypeRC2 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrKeyTypeCAST API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrKeyTypeECDSA API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrKeyTypeEC API_AVAILABLE(macos(10.9), ios(4.0));
extern const CFStringRef _Nonnull kSecAttrKeyTypeECSECPrimeRandom API_AVAILABLE(macos(10.12), ios(10.0));
extern const CFStringRef _Nonnull kSecAttrPRFHmacAlgSHA1 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrPRFHmacAlgSHA224 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrPRFHmacAlgSHA256 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrPRFHmacAlgSHA384 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecAttrPRFHmacAlgSHA512 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecMatchPolicy API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecMatchItemList API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecMatchSearchList API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecMatchIssuers API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecMatchEmailAddressIfPresent API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecMatchSubjectContains API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecMatchHostOrSubdomainOfHost API_AVAILABLE(macos(15.0), ios(18.0));
extern const CFStringRef _Nonnull kSecMatchSubjectStartsWith API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecMatchSubjectEndsWith API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecMatchSubjectWholeString API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecMatchCaseInsensitive API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecMatchDiacriticInsensitive API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecMatchWidthInsensitive API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecMatchTrustedOnly API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecMatchValidOnDate API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecMatchLimit API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecMatchLimitOne API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecMatchLimitAll API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecReturnData API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecReturnAttributes API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecReturnRef API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecReturnPersistentRef API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecValueData API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecValueRef API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecValuePersistentRef API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef kSecUseItemList API_AVAILABLE(macos(10.6)) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0), watchos(1.0, 5.0), macCatalyst(13.0, 13.0));
extern const CFStringRef _Nonnull kSecUseKeychain API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecUseOperationPrompt API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0));
extern const CFStringRef _Nonnull kSecUseNoAuthenticationUI API_DEPRECATED("No longer supported.", macos(10.10, 10.11), ios(8.0, 9.0));
extern const CFStringRef _Nonnull kSecUseAuthenticationUI API_AVAILABLE(macos(10.11), ios(9.0));
extern const CFStringRef _Nonnull kSecUseAuthenticationContext API_AVAILABLE(macos(10.11), ios(9.0));
extern const CFStringRef _Nonnull kSecUseDataProtectionKeychain API_AVAILABLE(macos(10.15), ios(13.0));
extern const CFStringRef kSecUseUserIndependentKeychain API_AVAILABLE(tvos(16.0)) API_UNAVAILABLE(macos, ios, watchos, macCatalyst);
extern const CFStringRef _Nonnull kSecUseAuthenticationUIAllow API_DEPRECATED("No longer supported.", macos(10.11, 11.0), ios(9.0, 14.0));
extern const CFStringRef _Nonnull kSecUseAuthenticationUIFail API_DEPRECATED("No longer supported.", macos(10.11, 11.0), ios(9.0, 14.0));
extern const CFStringRef _Nonnull kSecUseAuthenticationUISkip API_AVAILABLE(macos(10.11), ios(9.0));
extern const CFStringRef _Nonnull kSecAttrTokenIDSecureEnclave API_AVAILABLE(macos(10.12), ios(9.0));
extern const CFStringRef _Nonnull kSecAttrAccessGroupToken API_AVAILABLE(macos(10.12), ios(10.0));
/// Finds items in the keychain, and gives what the query asks to return.
OSStatus SecItemCopyMatching(CFDictionaryRef _Nonnull query, __attribute__((cf_returns_retained)) CFTypeRef _Nullable *result) API_AVAILABLE(macos(10.6), ios(2.0));
/// Adds an item to the keychain, and gives what the attributes ask to return.
OSStatus SecItemAdd(CFDictionaryRef _Nonnull attributes, __attribute__((cf_returns_retained)) CFTypeRef _Nullable *result) API_AVAILABLE(macos(10.6), ios(2.0));
/// Changes all items that a query finds.
OSStatus SecItemUpdate(CFDictionaryRef _Nonnull query, CFDictionaryRef _Nonnull attributesToUpdate) API_AVAILABLE(macos(10.6), ios(2.0));
/// Removes all items that a query finds.
OSStatus SecItemDelete(CFDictionaryRef _Nonnull query) API_AVAILABLE(macos(10.6), ios(2.0));

#ifdef __cplusplus
}
#endif
