#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRCertificates.h>
#import <Matter/MTRDefines.h>
#import <Matter/MTROperationalCertificateIssuer.h>

@protocol MTRKeypair;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDeviceControllerStartupParams : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithIPK:(nonnull NSData *)ipk fabricID:(nonnull NSNumber *)fabricID nocSigner:(nonnull id<MTRKeypair>)nocSigner __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (nonnull instancetype)initWithIPK:(nonnull NSData *)ipk operationalKeypair:(nonnull id<MTRKeypair>)operationalKeypair operationalCertificate:(nonnull MTRCertificateDERBytes)operationalCertificate intermediateCertificate:(MTRCertificateDERBytes _Nullable)intermediateCertificate rootCertificate:(nonnull MTRCertificateDERBytes)rootCertificate __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
@property (readonly, copy, nonatomic, nullable) id<MTRKeypair> nocSigner;
@property (readonly, copy, nonatomic) NSNumber * _Nonnull fabricID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (readonly, copy, nonatomic) NSData * _Nonnull ipk;
@property (copy, nonatomic, nullable) NSNumber *vendorID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *nodeID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSSet<NSNumber *> *caseAuthenticatedTags API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic, nullable) MTRCertificateDERBytes rootCertificate;
@property (copy, nonatomic, nullable) MTRCertificateDERBytes intermediateCertificate;
@property (readonly, copy, nonatomic, nullable) MTRCertificateDERBytes operationalCertificate;
@property (nonatomic, strong, nullable) id<MTRKeypair> operationalKeypair;
@property (nonatomic, strong, nullable) id<MTROperationalCertificateIssuer> operationalCertificateIssuer API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (nonatomic, strong, nullable) dispatch_queue_t operationalCertificateIssuerQueue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

@interface MTRDeviceControllerStartupParams(Deprecated)
@property (readonly, assign, nonatomic) uint64_t fabricId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *vendorId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *nodeId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nonnull instancetype)initWithSigningKeypair:(nonnull id<MTRKeypair>)nocSigner fabricId:(uint64_t)fabricId ipk:(nonnull NSData *)ipk __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (nonnull instancetype)initWithOperationalKeypair:(nonnull id<MTRKeypair>)operationalKeypair operationalCertificate:(nonnull MTRCertificateDERBytes)operationalCertificate intermediateCertificate:(MTRCertificateDERBytes _Nullable)intermediateCertificate rootCertificate:(nonnull MTRCertificateDERBytes)rootCertificate ipk:(nonnull NSData *)ipk __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
@end

#ifdef __cplusplus
}
#endif
