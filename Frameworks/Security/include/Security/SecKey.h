#pragma once
#include <TargetConditionals.h>
#include <os/availability.h>
#include <Availability.h>
#include <Security/SecBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <dispatch/dispatch.h>
#include <sys/types.h>
#include <Security/SecAccess.h>
#include <Security/cssmtype.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) API_DEPRECATED("No longer supported.", macos(10.3, 12.0)) : int {
    kSecKeyKeyClass = 0,
    kSecKeyPrintName = 1,
    kSecKeyAlias = 2,
    kSecKeyPermanent = 3,
    kSecKeyPrivate = 4,
    kSecKeyModifiable = 5,
    kSecKeyLabel = 6,
    kSecKeyApplicationTag = 7,
    kSecKeyKeyCreator = 8,
    kSecKeyKeyType = 9,
    kSecKeyKeySizeInBits = 10,
    kSecKeyEffectiveKeySize = 11,
    kSecKeyStartDate = 12,
    kSecKeyEndDate = 13,
    kSecKeySensitive = 14,
    kSecKeyAlwaysSensitive = 15,
    kSecKeyExtractable = 16,
    kSecKeyNeverExtractable = 17,
    kSecKeyEncrypt = 18,
    kSecKeyDecrypt = 19,
    kSecKeyDerive = 20,
    kSecKeySign = 21,
    kSecKeyVerify = 22,
    kSecKeySignRecover = 23,
    kSecKeyVerifyRecover = 24,
    kSecKeyWrap = 25,
    kSecKeyUnwrap = 26
};
#else

enum API_DEPRECATED("No longer supported.", macos(10.3, 12.0)) {
    kSecKeyKeyClass = 0,
    kSecKeyPrintName = 1,
    kSecKeyAlias = 2,
    kSecKeyPermanent = 3,
    kSecKeyPrivate = 4,
    kSecKeyModifiable = 5,
    kSecKeyLabel = 6,
    kSecKeyApplicationTag = 7,
    kSecKeyKeyCreator = 8,
    kSecKeyKeyType = 9,
    kSecKeyKeySizeInBits = 10,
    kSecKeyEffectiveKeySize = 11,
    kSecKeyStartDate = 12,
    kSecKeyEndDate = 13,
    kSecKeySensitive = 14,
    kSecKeyAlwaysSensitive = 15,
    kSecKeyExtractable = 16,
    kSecKeyNeverExtractable = 17,
    kSecKeyEncrypt = 18,
    kSecKeyDecrypt = 19,
    kSecKeyDerive = 20,
    kSecKeySign = 21,
    kSecKeyVerify = 22,
    kSecKeySignRecover = 23,
    kSecKeyVerifyRecover = 24,
    kSecKeyWrap = 25,
    kSecKeyUnwrap = 26
};
#endif
#if TARGET_OS_OSX
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecCredentialType : uint32;
typedef enum SecCredentialType SecCredentialType;

enum API_DEPRECATED("No longer supported.", macos(10.3, 12.0)) SecCredentialType : uint32 {
    kSecCredentialTypeDefault = 0,
    kSecCredentialTypeWithUI,
    kSecCredentialTypeNoUI
};
#else
typedef uint32 SecCredentialType;

enum API_DEPRECATED("No longer supported.", macos(10.3, 12.0)) {
    kSecCredentialTypeDefault = 0,
    kSecCredentialTypeWithUI,
    kSecCredentialTypeNoUI
};
#endif
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecPadding : uint32_t;
typedef enum SecPadding SecPadding;

enum API_DEPRECATED("No longer supported.", macos(10.6, 12.0), ios(2.0, 15.0), tvos(4.0, 15.0), watchos(1.0, 8.0)) SecPadding : uint32_t {
    kSecPaddingNone = 0,
    kSecPaddingPKCS1 = 1,
    kSecPaddingOAEP = 2,
    kSecPaddingSigRaw = 16384,
    kSecPaddingPKCS1MD2 = 32768,
    kSecPaddingPKCS1MD5 = 32769,
    kSecPaddingPKCS1SHA1 = 32770,
    kSecPaddingPKCS1SHA224 = 32771,
    kSecPaddingPKCS1SHA256 = 32772,
    kSecPaddingPKCS1SHA384 = 32773,
    kSecPaddingPKCS1SHA512 = 32774
};
#else
typedef uint32_t SecPadding;

enum API_DEPRECATED("No longer supported.", macos(10.6, 12.0), ios(2.0, 15.0), tvos(4.0, 15.0), watchos(1.0, 8.0)) {
    kSecPaddingNone = 0,
    kSecPaddingPKCS1 = 1,
    kSecPaddingOAEP = 2,
    kSecPaddingSigRaw = 16384,
    kSecPaddingPKCS1MD2 = 32768,
    kSecPaddingPKCS1MD5 = 32769,
    kSecPaddingPKCS1SHA1 = 32770,
    kSecPaddingPKCS1SHA224 = 32771,
    kSecPaddingPKCS1SHA256 = 32772,
    kSecPaddingPKCS1SHA384 = 32773,
    kSecPaddingPKCS1SHA512 = 32774
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecKeySizes : uint32_t;
typedef enum SecKeySizes SecKeySizes;

enum API_DEPRECATED("No longer supported.", macos(10.9, 12.0)) SecKeySizes : uint32_t {
    kSecDefaultKeySize = 0,
    kSec3DES192 = 192,
    kSecAES128 = 128,
    kSecAES192 = 192,
    kSecAES256 = 256,
    kSecp192r1 = 192,
    kSecp256r1 = 256,
    kSecp384r1 = 384,
    kSecp521r1 = 521,
    kSecRSAMin = 1024,
    kSecRSAMax = 4096
};
#else
typedef uint32_t SecKeySizes;

enum API_DEPRECATED("No longer supported.", macos(10.9, 12.0)) {
    kSecDefaultKeySize = 0,
    kSec3DES192 = 192,
    kSecAES128 = 128,
    kSecAES192 = 192,
    kSecAES256 = 256,
    kSecp192r1 = 192,
    kSecp256r1 = 256,
    kSecp384r1 = 384,
    kSecp521r1 = 521,
    kSecRSAMin = 1024,
    kSecRSAMax = 4096
};
#endif
extern const CFStringRef _Nonnull kSecPrivateKeyAttrs API_AVAILABLE(macos(10.8), ios(2.0), tvos(4.0), watchos(1.0));
extern const CFStringRef _Nonnull kSecPublicKeyAttrs API_AVAILABLE(macos(10.8), ios(2.0), tvos(4.0), watchos(1.0));
/// The Core Foundation type of keys.
CFTypeID SecKeyGetTypeID(void) API_AVAILABLE(macos(10.3), ios(2.0), tvos(4.0), watchos(1.0));
#if TARGET_OS_OSX
OSStatus SecKeyCreatePair(SecKeychainRef _Nullable keychainRef, CSSM_ALGORITHMS algorithm, uint32 keySizeInBits, CSSM_CC_HANDLE contextHandle, CSSM_KEYUSE publicKeyUsage, uint32 publicKeyAttr, CSSM_KEYUSE privateKeyUsage, uint32 privateKeyAttr, SecAccessRef _Nullable initialAccess, __attribute__((cf_returns_retained)) SecKeyRef _Nullable *publicKey, __attribute__((cf_returns_retained)) SecKeyRef _Nullable *privateKey) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeyGenerate(SecKeychainRef _Nullable keychainRef, CSSM_ALGORITHMS algorithm, uint32 keySizeInBits, CSSM_CC_HANDLE contextHandle, CSSM_KEYUSE keyUsage, uint32 keyAttr, SecAccessRef _Nullable initialAccess, __attribute__((cf_returns_retained)) SecKeyRef _Nullable *keyRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Fails, as there are no such structures of keys.
OSStatus SecKeyGetCSSMKey(SecKeyRef _Nonnull key, const CSSM_KEY * _Nullable * _Nonnull cssmKey) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Fails, as there are no providers of cryptography.
OSStatus SecKeyGetCSPHandle(SecKeyRef _Nonnull keyRef, CSSM_CSP_HANDLE * _Nonnull cspHandle) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Fails, as there are no such credentials.
OSStatus SecKeyGetCredentials(SecKeyRef _Nonnull keyRef, CSSM_ACL_AUTHORIZATION_TAG operation, SecCredentialType credentialType, const CSSM_ACCESS_CREDENTIALS * _Nullable * _Nonnull outCredentials) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
#endif
__attribute__((cf_returns_retained)) SecKeyRef SecKeyGenerateSymmetric(CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 12.0));
/// Makes a key from its bytes, as SecKeyCreateWithData does.
SecKeyRef _Nullable SecKeyCreateFromData(CFDictionaryRef _Nonnull parameters, CFDataRef _Nonnull keyData, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 12.0));
typedef void (^SecKeyGeneratePairBlock)(SecKeyRef _Nonnull, SecKeyRef _Nonnull, CFErrorRef _Nonnull);
void SecKeyGeneratePairAsync(CFDictionaryRef _Nonnull parameters, dispatch_queue_t _Nonnull deliveryQueue, SecKeyGeneratePairBlock _Nonnull result) API_DEPRECATED("No longer supported.", macos(10.7, 12.0));
__attribute__((cf_returns_retained)) SecKeyRef SecKeyDeriveFromPassword(CFStringRef _Nonnull password, CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 12.0));
CFDataRef _Nullable SecKeyWrapSymmetric(SecKeyRef _Nonnull keyToWrap, SecKeyRef _Nonnull wrappingKey, CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 12.0));
SecKeyRef _Nullable SecKeyUnwrapSymmetric(CFDataRef _Nullable * _Nonnull keyToUnwrap, SecKeyRef _Nonnull unwrappingKey, CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 12.0));
/// Makes a private key, and gives it and its public one.
OSStatus SecKeyGeneratePair(CFDictionaryRef _Nonnull parameters, __attribute__((cf_returns_retained)) SecKeyRef _Nullable *publicKey, __attribute__((cf_returns_retained)) SecKeyRef _Nullable *privateKey) API_DEPRECATED("No longer supported.", macos(10.7, 12.0), ios(2.0, 15.0), tvos(4.0, 15.0), watchos(1.0, 8.0));
/// Makes a private key, and keeps it in the keychain if the attributes say so.
SecKeyRef _Nullable SecKeyCreateRandomKey(CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// Makes a key from the bytes that SecKeyCopyExternalRepresentation gives.
SecKeyRef _Nullable SecKeyCreateWithData(CFDataRef _Nonnull keyData, CFDictionaryRef _Nonnull attributes, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// Gives the size of a key's blocks in bytes.
size_t SecKeyGetBlockSize(SecKeyRef _Nonnull key) API_AVAILABLE(macos(10.6), ios(2.0), tvos(4.0), watchos(1.0));
/// Gives the bytes of a key: PKCS #1 for RSA, and X9.63 for a curve.
CFDataRef _Nullable SecKeyCopyExternalRepresentation(SecKeyRef _Nonnull key, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// Gives what is known about a key.
CFDictionaryRef _Nullable SecKeyCopyAttributes(SecKeyRef _Nonnull key) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// Gives the public key of a private one, or a public key again.
SecKeyRef _Nullable SecKeyCopyPublicKey(SecKeyRef _Nonnull key) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
typedef CFStringRef SecKeyAlgorithm __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureRaw API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureDigestPKCS1v15Raw API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA1 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA224 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA256 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA384 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA512 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureMessagePKCS1v15SHA1 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureMessagePKCS1v15SHA224 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureMessagePKCS1v15SHA256 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureMessagePKCS1v15SHA384 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureMessagePKCS1v15SHA512 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureDigestPSSSHA1 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureDigestPSSSHA224 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureDigestPSSSHA256 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureDigestPSSSHA384 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureDigestPSSSHA512 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureMessagePSSSHA1 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureMessagePSSSHA224 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureMessagePSSSHA256 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureMessagePSSSHA384 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSASignatureMessagePSSSHA512 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureDigestX962 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureDigestX962SHA1 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureDigestX962SHA224 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureDigestX962SHA256 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureDigestX962SHA384 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureDigestX962SHA512 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureMessageX962SHA1 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureMessageX962SHA224 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureMessageX962SHA256 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureMessageX962SHA384 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureMessageX962SHA512 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureDigestRFC4754 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureDigestRFC4754SHA1 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureDigestRFC4754SHA224 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureDigestRFC4754SHA256 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureDigestRFC4754SHA384 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureDigestRFC4754SHA512 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureMessageRFC4754SHA1 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureMessageRFC4754SHA224 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureMessageRFC4754SHA256 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureMessageRFC4754SHA384 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureMessageRFC4754SHA512 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDSASignatureRFC4754 API_DEPRECATED("No longer supported.", macos(10.12, 14.0), ios(10.0, 17.0), tvos(10.0, 17.0), watchos(3.0, 10.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSAEncryptionRaw API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSAEncryptionPKCS1 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSAEncryptionOAEPSHA1 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSAEncryptionOAEPSHA224 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSAEncryptionOAEPSHA256 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSAEncryptionOAEPSHA384 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSAEncryptionOAEPSHA512 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSAEncryptionOAEPSHA1AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSAEncryptionOAEPSHA224AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSAEncryptionOAEPSHA256AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSAEncryptionOAEPSHA384AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmRSAEncryptionOAEPSHA512AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionStandardX963SHA1AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionStandardX963SHA224AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionStandardX963SHA256AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionStandardX963SHA384AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionStandardX963SHA512AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionCofactorX963SHA1AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionCofactorX963SHA224AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionCofactorX963SHA256AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionCofactorX963SHA384AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionCofactorX963SHA512AESGCM API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionStandardVariableIVX963SHA224AESGCM API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionStandardVariableIVX963SHA256AESGCM API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionStandardVariableIVX963SHA384AESGCM API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionStandardVariableIVX963SHA512AESGCM API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionCofactorVariableIVX963SHA224AESGCM API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionCofactorVariableIVX963SHA256AESGCM API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionCofactorVariableIVX963SHA384AESGCM API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECIESEncryptionCofactorVariableIVX963SHA512AESGCM API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDHKeyExchangeStandard API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDHKeyExchangeStandardX963SHA1 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDHKeyExchangeStandardX963SHA224 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDHKeyExchangeStandardX963SHA256 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDHKeyExchangeStandardX963SHA384 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDHKeyExchangeStandardX963SHA512 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDHKeyExchangeCofactor API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDHKeyExchangeCofactorX963SHA1 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDHKeyExchangeCofactorX963SHA224 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDHKeyExchangeCofactorX963SHA256 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDHKeyExchangeCofactorX963SHA384 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyAlgorithm _Nonnull kSecKeyAlgorithmECDHKeyExchangeCofactorX963SHA512 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// Signs a message or its digest with a private key.
CFDataRef _Nullable SecKeyCreateSignature(SecKeyRef _Nonnull key, SecKeyAlgorithm _Nonnull algorithm, CFDataRef _Nonnull dataToSign, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// Checks a signature of a message or its digest with a public key.
Boolean SecKeyVerifySignature(SecKeyRef _Nonnull key, SecKeyAlgorithm _Nonnull algorithm, CFDataRef _Nonnull signedData, CFDataRef _Nonnull signature, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// Encrypts data for the owner of a public key.
CFDataRef _Nullable SecKeyCreateEncryptedData(SecKeyRef _Nonnull key, SecKeyAlgorithm _Nonnull algorithm, CFDataRef _Nonnull plaintext, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// Decrypts data with a private key.
CFDataRef _Nullable SecKeyCreateDecryptedData(SecKeyRef _Nonnull key, SecKeyAlgorithm _Nonnull algorithm, CFDataRef _Nonnull ciphertext, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
typedef CFStringRef SecKeyKeyExchangeParameter __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyKeyExchangeParameter _Nonnull kSecKeyKeyExchangeParameterRequestedSize API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
extern const SecKeyKeyExchangeParameter _Nonnull kSecKeyKeyExchangeParameterSharedInfo API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// Agrees on a secret with the owner of another key of the same curve.
CFDataRef _Nullable SecKeyCopyKeyExchangeResult(SecKeyRef _Nonnull privateKey, SecKeyAlgorithm _Nonnull algorithm, SecKeyRef _Nonnull publicKey, CFDictionaryRef _Nonnull parameters, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecKeyOperationType : CFIndex;
typedef enum SecKeyOperationType SecKeyOperationType;

enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) SecKeyOperationType : CFIndex {
    /// Make a signature.
    kSecKeyOperationTypeSign = 0,
    /// Check a signature.
    kSecKeyOperationTypeVerify = 1,
    /// Encrypt data.
    kSecKeyOperationTypeEncrypt = 2,
    /// Decrypt data.
    kSecKeyOperationTypeDecrypt = 3,
    /// Agree on a secret.
    kSecKeyOperationTypeKeyExchange = 4
};
#else
typedef CFIndex SecKeyOperationType;

enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) {
    /// Make a signature.
    kSecKeyOperationTypeSign = 0,
    /// Check a signature.
    kSecKeyOperationTypeVerify = 1,
    /// Encrypt data.
    kSecKeyOperationTypeEncrypt = 2,
    /// Decrypt data.
    kSecKeyOperationTypeDecrypt = 3,
    /// Agree on a secret.
    kSecKeyOperationTypeKeyExchange = 4
};
#endif
/// Tells whether a key can be used in some way with an algorithm.
Boolean SecKeyIsAlgorithmSupported(SecKeyRef _Nonnull key, SecKeyOperationType operation, SecKeyAlgorithm _Nonnull algorithm) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));

#ifdef __cplusplus
}
#endif
