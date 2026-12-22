#pragma once
#include <os/availability.h>
#include <NetworkExtension/NEVPNProtocolIPSec.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) NEVPNIKEv2EncryptionAlgorithm : NSInteger;
typedef enum NEVPNIKEv2EncryptionAlgorithm NEVPNIKEv2EncryptionAlgorithm;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEVPNIKEv2EncryptionAlgorithm : NSInteger {
    NEVPNIKEv2EncryptionAlgorithmDES API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 1,
    NEVPNIKEv2EncryptionAlgorithm3DES API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 2,
    NEVPNIKEv2EncryptionAlgorithmAES128 API_DEPRECATED("No longer supported.", macos(10.11, 14.0), ios(8.0, 17.0), tvos(17.0, 17.0)) = 3,
    NEVPNIKEv2EncryptionAlgorithmAES256 = 4,
    NEVPNIKEv2EncryptionAlgorithmAES128GCM API_DEPRECATED("No longer supported.", macos(10.11, 14.0), ios(8.3, 17.0), tvos(17.0, 17.0)) API_UNAVAILABLE(watchos) = 5,
    NEVPNIKEv2EncryptionAlgorithmAES256GCM API_AVAILABLE(macos(10.11), ios(8.3), tvos(17.0)) API_UNAVAILABLE(watchos) = 6,
    NEVPNIKEv2EncryptionAlgorithmChaCha20Poly1305 API_AVAILABLE(macos(10.15), ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos) = 7
};
#else

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEVPNIKEv2EncryptionAlgorithmDES API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 1,
    NEVPNIKEv2EncryptionAlgorithm3DES API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 2,
    NEVPNIKEv2EncryptionAlgorithmAES128 API_DEPRECATED("No longer supported.", macos(10.11, 14.0), ios(8.0, 17.0), tvos(17.0, 17.0)) = 3,
    NEVPNIKEv2EncryptionAlgorithmAES256 = 4,
    NEVPNIKEv2EncryptionAlgorithmAES128GCM API_DEPRECATED("No longer supported.", macos(10.11, 14.0), ios(8.3, 17.0), tvos(17.0, 17.0)) API_UNAVAILABLE(watchos) = 5,
    NEVPNIKEv2EncryptionAlgorithmAES256GCM API_AVAILABLE(macos(10.11), ios(8.3), tvos(17.0)) API_UNAVAILABLE(watchos) = 6,
    NEVPNIKEv2EncryptionAlgorithmChaCha20Poly1305 API_AVAILABLE(macos(10.15), ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos) = 7
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEVPNIKEv2IntegrityAlgorithm : NSInteger;
typedef enum NEVPNIKEv2IntegrityAlgorithm NEVPNIKEv2IntegrityAlgorithm;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEVPNIKEv2IntegrityAlgorithm : NSInteger {
    NEVPNIKEv2IntegrityAlgorithmSHA96 API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 1,
    NEVPNIKEv2IntegrityAlgorithmSHA160 API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 2,
    NEVPNIKEv2IntegrityAlgorithmSHA256 = 3,
    NEVPNIKEv2IntegrityAlgorithmSHA384 = 4,
    NEVPNIKEv2IntegrityAlgorithmSHA512 = 5
};
#else
typedef NSInteger NEVPNIKEv2IntegrityAlgorithm;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEVPNIKEv2IntegrityAlgorithmSHA96 API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 1,
    NEVPNIKEv2IntegrityAlgorithmSHA160 API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 2,
    NEVPNIKEv2IntegrityAlgorithmSHA256 = 3,
    NEVPNIKEv2IntegrityAlgorithmSHA384 = 4,
    NEVPNIKEv2IntegrityAlgorithmSHA512 = 5
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEVPNIKEv2DeadPeerDetectionRate : NSInteger;
typedef enum NEVPNIKEv2DeadPeerDetectionRate NEVPNIKEv2DeadPeerDetectionRate;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEVPNIKEv2DeadPeerDetectionRate : NSInteger {
    NEVPNIKEv2DeadPeerDetectionRateNone = 0,
    NEVPNIKEv2DeadPeerDetectionRateLow = 1,
    NEVPNIKEv2DeadPeerDetectionRateMedium = 2,
    NEVPNIKEv2DeadPeerDetectionRateHigh = 3
};
#else
typedef NSInteger NEVPNIKEv2DeadPeerDetectionRate;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEVPNIKEv2DeadPeerDetectionRateNone = 0,
    NEVPNIKEv2DeadPeerDetectionRateLow = 1,
    NEVPNIKEv2DeadPeerDetectionRateMedium = 2,
    NEVPNIKEv2DeadPeerDetectionRateHigh = 3
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEVPNIKEv2DiffieHellmanGroup : NSInteger;
typedef enum NEVPNIKEv2DiffieHellmanGroup NEVPNIKEv2DiffieHellmanGroup;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEVPNIKEv2DiffieHellmanGroup : NSInteger {
    NEVPNIKEv2DiffieHellmanGroupInvalid = 0,
    NEVPNIKEv2DiffieHellmanGroup1 API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 1,
    NEVPNIKEv2DiffieHellmanGroup2 API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 2,
    NEVPNIKEv2DiffieHellmanGroup5 API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 5,
    NEVPNIKEv2DiffieHellmanGroup14 = 14,
    NEVPNIKEv2DiffieHellmanGroup15 = 15,
    NEVPNIKEv2DiffieHellmanGroup16 = 16,
    NEVPNIKEv2DiffieHellmanGroup17 = 17,
    NEVPNIKEv2DiffieHellmanGroup18 = 18,
    NEVPNIKEv2DiffieHellmanGroup19 = 19,
    NEVPNIKEv2DiffieHellmanGroup20 = 20,
    NEVPNIKEv2DiffieHellmanGroup21 = 21,
    NEVPNIKEv2DiffieHellmanGroup31 API_AVAILABLE(macos(10.15), ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos) = 31,
    NEVPNIKEv2DiffieHellmanGroup32 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) = 32
};
#else
typedef NSInteger NEVPNIKEv2DiffieHellmanGroup;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEVPNIKEv2DiffieHellmanGroupInvalid = 0,
    NEVPNIKEv2DiffieHellmanGroup1 API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 1,
    NEVPNIKEv2DiffieHellmanGroup2 API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 2,
    NEVPNIKEv2DiffieHellmanGroup5 API_OBSOLETED("No longer supported.", macos(10.11, 14.0, 26.0), ios(8.0, 17.0, 26.0), visionos(1.0, 1.0, 26.0)) API_UNAVAILABLE(watchos, tvos) = 5,
    NEVPNIKEv2DiffieHellmanGroup14 = 14,
    NEVPNIKEv2DiffieHellmanGroup15 = 15,
    NEVPNIKEv2DiffieHellmanGroup16 = 16,
    NEVPNIKEv2DiffieHellmanGroup17 = 17,
    NEVPNIKEv2DiffieHellmanGroup18 = 18,
    NEVPNIKEv2DiffieHellmanGroup19 = 19,
    NEVPNIKEv2DiffieHellmanGroup20 = 20,
    NEVPNIKEv2DiffieHellmanGroup21 = 21,
    NEVPNIKEv2DiffieHellmanGroup31 API_AVAILABLE(macos(10.15), ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos) = 31,
    NEVPNIKEv2DiffieHellmanGroup32 API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) = 32
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEVPNIKEv2PostQuantumKeyExchangeMethod : NSInteger;
typedef enum NEVPNIKEv2PostQuantumKeyExchangeMethod NEVPNIKEv2PostQuantumKeyExchangeMethod;

enum API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) NEVPNIKEv2PostQuantumKeyExchangeMethod : NSInteger {
    NEVPNIKEv2PostQuantumKeyExchangeMethodNone = 0,
    NEVPNIKEv2PostQuantumKeyExchangeMethod36 = 36,
    NEVPNIKEv2PostQuantumKeyExchangeMethod37 = 37
};
#else
typedef NSInteger NEVPNIKEv2PostQuantumKeyExchangeMethod;

enum API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) {
    NEVPNIKEv2PostQuantumKeyExchangeMethodNone = 0,
    NEVPNIKEv2PostQuantumKeyExchangeMethod36 = 36,
    NEVPNIKEv2PostQuantumKeyExchangeMethod37 = 37
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEVPNIKEv2CertificateType : NSInteger;
typedef enum NEVPNIKEv2CertificateType NEVPNIKEv2CertificateType;

enum API_AVAILABLE(macos(10.11), ios(8.3), tvos(17.0)) API_UNAVAILABLE(watchos) NEVPNIKEv2CertificateType : NSInteger {
    NEVPNIKEv2CertificateTypeRSA = 1,
    NEVPNIKEv2CertificateTypeECDSA256 = 2,
    NEVPNIKEv2CertificateTypeECDSA384 = 3,
    NEVPNIKEv2CertificateTypeECDSA521 = 4,
    NEVPNIKEv2CertificateTypeEd25519 API_AVAILABLE(macos(10.15), ios(13.0)) API_UNAVAILABLE(watchos, tvos) = 5,
    NEVPNIKEv2CertificateTypeRSAPSS API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) = 6
};
#else
typedef NSInteger NEVPNIKEv2CertificateType;

enum API_AVAILABLE(macos(10.11), ios(8.3), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEVPNIKEv2CertificateTypeRSA = 1,
    NEVPNIKEv2CertificateTypeECDSA256 = 2,
    NEVPNIKEv2CertificateTypeECDSA384 = 3,
    NEVPNIKEv2CertificateTypeECDSA521 = 4,
    NEVPNIKEv2CertificateTypeEd25519 API_AVAILABLE(macos(10.15), ios(13.0)) API_UNAVAILABLE(watchos, tvos) = 5,
    NEVPNIKEv2CertificateTypeRSAPSS API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) = 6
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEVPNIKEv2TLSVersion : NSInteger;
typedef enum NEVPNIKEv2TLSVersion NEVPNIKEv2TLSVersion;

enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEVPNIKEv2TLSVersion : NSInteger {
    NEVPNIKEv2TLSVersionDefault = 0,
    NEVPNIKEv2TLSVersion1_0 = 1,
    NEVPNIKEv2TLSVersion1_1 = 2,
    NEVPNIKEv2TLSVersion1_2 = 3,
    NEVPNIKEv2TLSVersion1_3 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) = 4
};
#else
typedef NSInteger NEVPNIKEv2TLSVersion;

enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEVPNIKEv2TLSVersionDefault = 0,
    NEVPNIKEv2TLSVersion1_0 = 1,
    NEVPNIKEv2TLSVersion1_1 = 2,
    NEVPNIKEv2TLSVersion1_2 = 3,
    NEVPNIKEv2TLSVersion1_3 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) = 4
};
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEVPNIKEv2SecurityAssociationParameters : NSObject <NSSecureCoding, NSCopying>
@property NEVPNIKEv2EncryptionAlgorithm encryptionAlgorithm API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property NEVPNIKEv2IntegrityAlgorithm integrityAlgorithm API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property NEVPNIKEv2DiffieHellmanGroup diffieHellmanGroup API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy) NSArray<NSNumber *> *postQuantumKeyExchangeMethods API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@property int32_t lifetimeMinutes API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos)
@interface NEVPNIKEv2PPKConfiguration : NSObject <NSCopying>
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier keychainReference:(nonnull NSData *)keychainReference;
@property (readonly, copy) NSString * _Nonnull identifier;
@property (readonly, copy) NSData * _Nonnull keychainReference;
@property BOOL isMandatory;
@end

API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEVPNProtocolIKEv2 : NEVPNProtocolIPSec
@property NEVPNIKEv2DeadPeerDetectionRate deadPeerDetectionRate API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *serverCertificateIssuerCommonName API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *serverCertificateCommonName API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property NEVPNIKEv2CertificateType certificateType API_AVAILABLE(ios(8.3), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property BOOL useConfigurationAttributeInternalIPSubnet API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NEVPNIKEv2SecurityAssociationParameters *IKESecurityAssociationParameters API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NEVPNIKEv2SecurityAssociationParameters *childSecurityAssociationParameters API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property BOOL disableMOBIKE API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property BOOL disableRedirect API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property BOOL enablePFS API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property BOOL allowPostQuantumKeyExchangeFallback API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@property BOOL enableRevocationCheck API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property BOOL strictRevocationCheck API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property NEVPNIKEv2TLSVersion minimumTLSVersion API_AVAILABLE(ios(11.0), macos(10.13), tvos(17.0)) API_UNAVAILABLE(watchos);
@property NEVPNIKEv2TLSVersion maximumTLSVersion API_AVAILABLE(ios(11.0), macos(10.13), tvos(17.0)) API_UNAVAILABLE(watchos);
@property BOOL enableFallback API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property NSUInteger mtu API_AVAILABLE(ios(14.0), macos(11.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NEVPNIKEv2PPKConfiguration *ppkConfiguration API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
