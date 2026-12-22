#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRCSRInfo.h>
#import <Matter/MTRCertificates.h>
#import <Matter/MTRDefines.h>
#import <Matter/MTRDeviceAttestationInfo.h>

@class MTRDeviceController;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTROperationalCertificateChain : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithOperationalCertificate:(nonnull MTRCertificateDERBytes)operationalCertificate intermediateCertificate:(nullable MTRCertificateDERBytes)intermediateCertificate rootCertificate:(nonnull MTRCertificateDERBytes)rootCertificate adminSubject:(nullable NSNumber *)adminSubject;
@property (copy, nonatomic) MTRCertificateDERBytes _Nonnull operationalCertificate;
@property (copy, nonatomic, nullable) MTRCertificateDERBytes intermediateCertificate;
@property (copy, nonatomic) MTRCertificateDERBytes _Nonnull rootCertificate;
@property (copy, nonatomic, nullable) NSNumber *adminSubject;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4))
@protocol MTROperationalCertificateIssuer
- (void)issueOperationalCertificateForRequest:(nonnull MTROperationalCSRInfo *)csrInfo attestationInfo:(nonnull MTRDeviceAttestationInfo *)attestationInfo controller:(nonnull MTRDeviceController *)controller completion:(nonnull void (^)(MTROperationalCertificateChain * _Nullable __strong, NSError * _Nullable))completion;
@property (readonly, nonatomic) BOOL shouldSkipAttestationCertificateValidation;
@end

typedef void (^MTRNOCChainGenerationCompleteHandler)(NSData * _Nonnull __strong, NSData * _Nonnull __strong, NSData * _Nonnull __strong, NSData * _Nullable __strong, NSNumber * _Nullable __strong, NSError * _Nullable * _Nullable) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4))
@protocol MTRNOCChainIssuer <NSObject>
- (void)onNOCChainGenerationNeeded:(nonnull CSRInfo *)csrInfo attestationInfo:(nonnull AttestationInfo *)attestationInfo onNOCChainGenerationComplete:(nonnull MTRNOCChainGenerationCompleteHandler)onNOCChainGenerationComplete;
@end

#ifdef __cplusplus
}
#endif
