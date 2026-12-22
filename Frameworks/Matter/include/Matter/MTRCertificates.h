#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRDefines.h>

@protocol MTRKeypair;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRCertificates : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (MTRCertificateDERBytes _Nullable)createRootCertificate:(nonnull id<MTRKeypair>)keypair issuerID:(NSNumber * _Nullable)issuerID fabricID:(NSNumber * _Nullable)fabricID validityPeriod:(nonnull NSDateInterval *)validityPeriod error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.6), macos(13.5), watchos(9.6), tvos(16.6));
+ (MTRCertificateDERBytes _Nullable)createRootCertificate:(nonnull id<MTRKeypair>)keypair issuerID:(NSNumber * _Nullable)issuerID fabricID:(NSNumber * _Nullable)fabricID error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
+ (MTRCertificateDERBytes _Nullable)createIntermediateCertificate:(nonnull id<MTRKeypair>)rootKeypair rootCertificate:(nonnull MTRCertificateDERBytes)rootCertificate intermediatePublicKey:(nonnull SecKeyRef)intermediatePublicKey issuerID:(NSNumber * _Nullable)issuerID fabricID:(NSNumber * _Nullable)fabricID validityPeriod:(nonnull NSDateInterval *)validityPeriod error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.6), macos(13.5), watchos(9.6), tvos(16.6));
+ (MTRCertificateDERBytes _Nullable)createIntermediateCertificate:(nonnull id<MTRKeypair>)rootKeypair rootCertificate:(nonnull MTRCertificateDERBytes)rootCertificate intermediatePublicKey:(nonnull SecKeyRef)intermediatePublicKey issuerID:(NSNumber * _Nullable)issuerID fabricID:(NSNumber * _Nullable)fabricID error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
+ (MTRCertificateDERBytes _Nullable)createOperationalCertificate:(nonnull id<MTRKeypair>)signingKeypair signingCertificate:(nonnull MTRCertificateDERBytes)signingCertificate operationalPublicKey:(nonnull SecKeyRef)operationalPublicKey fabricID:(nonnull NSNumber *)fabricID nodeID:(nonnull NSNumber *)nodeID caseAuthenticatedTags:(NSSet<NSNumber *> * _Nullable)caseAuthenticatedTags validityPeriod:(nonnull NSDateInterval *)validityPeriod error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.6), macos(13.5), watchos(9.6), tvos(16.6));
+ (MTRCertificateDERBytes _Nullable)createOperationalCertificate:(nonnull id<MTRKeypair>)signingKeypair signingCertificate:(nonnull MTRCertificateDERBytes)signingCertificate operationalPublicKey:(nonnull SecKeyRef)operationalPublicKey fabricID:(nonnull NSNumber *)fabricID nodeID:(nonnull NSNumber *)nodeID caseAuthenticatedTags:(NSSet<NSNumber *> * _Nullable)caseAuthenticatedTags error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
+ (BOOL)keypair:(nonnull id<MTRKeypair>)keypair matchesCertificate:(nonnull NSData *)certificate;
+ (BOOL)isCertificate:(nonnull MTRCertificateDERBytes)certificate1 equalTo:(nonnull MTRCertificateDERBytes)certificate2;
+ (MTRCSRDERBytes _Nullable)createCertificateSigningRequest:(nonnull id<MTRKeypair>)keypair error:(NSError * _Nullable * _Nullable)error;
+ (MTRCertificateTLVBytes _Nullable)convertX509Certificate:(nonnull MTRCertificateDERBytes)x509Certificate;
+ (MTRCertificateDERBytes _Nullable)convertMatterCertificate:(nonnull MTRCertificateTLVBytes)matterCertificate __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
+ (NSData * _Nullable)publicKeyFromCSR:(nonnull MTRCSRDERBytes)csr error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
@end

@interface MTRCertificates(Deprecated)
+ (nullable NSData *)generateRootCertificate:(nonnull id<MTRKeypair>)keypair issuerId:(nullable NSNumber *)issuerId fabricId:(nullable NSNumber *)fabricId error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
+ (nullable NSData *)generateIntermediateCertificate:(nonnull id<MTRKeypair>)rootKeypair rootCertificate:(nonnull NSData *)rootCertificate intermediatePublicKey:(nonnull SecKeyRef)intermediatePublicKey issuerId:(nullable NSNumber *)issuerId fabricId:(nullable NSNumber *)fabricId error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
+ (nullable NSData *)generateOperationalCertificate:(nonnull id<MTRKeypair>)signingKeypair signingCertificate:(nonnull NSData *)signingCertificate operationalPublicKey:(nonnull SecKeyRef)operationalPublicKey fabricId:(nonnull NSNumber *)fabricId nodeId:(nonnull NSNumber *)nodeId caseAuthenticatedTags:(NSArray<NSNumber *> * _Nullable)caseAuthenticatedTags error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
+ (nullable NSData *)generateCertificateSigningRequest:(nonnull id<MTRKeypair>)keypair error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
@end

#ifdef __cplusplus
}
#endif
