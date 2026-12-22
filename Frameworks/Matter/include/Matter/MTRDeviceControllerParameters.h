#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>
#import <Matter/MTRDeviceControllerStorageDelegate.h>
#import <Matter/MTRDeviceStorageBehaviorConfiguration.h>
#import <Matter/MTROTAProviderDelegate.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRDeviceControllerAbstractParameters : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (assign, nonatomic) BOOL startSuspended;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRDeviceControllerParameters : MTRDeviceControllerAbstractParameters
@property (copy, nonatomic, nullable) NSArray<MTRCertificateDERBytes> *productAttestationAuthorityCertificates;
@property (copy, nonatomic, nullable) NSArray<MTRCertificateDERBytes> *certificationDeclarationCertificates;
@property (assign, nonatomic) BOOL shouldAdvertiseOperational;
- (void)setOperationalCertificateIssuer:(nonnull id<MTROperationalCertificateIssuer>)operationalCertificateIssuer queue:(nonnull dispatch_queue_t)queue;
- (void)setOTAProviderDelegate:(nonnull id<MTROTAProviderDelegate>)otaProviderDelegate queue:(nonnull dispatch_queue_t)queue;
@property (assign, nonatomic) NSUInteger concurrentSubscriptionEstablishmentsAllowedOnThread API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic, nullable) MTRDeviceStorageBehaviorConfiguration *storageBehaviorConfiguration;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRDeviceControllerExternalCertificateParameters : MTRDeviceControllerParameters
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithStorageDelegate:(nonnull id<MTRDeviceControllerStorageDelegate>)storageDelegate storageDelegateQueue:(nonnull dispatch_queue_t)storageDelegateQueue uniqueIdentifier:(nonnull NSUUID *)uniqueIdentifier ipk:(nonnull NSData *)ipk vendorID:(nonnull NSNumber *)vendorID operationalKeypair:(nonnull id<MTRKeypair>)operationalKeypair operationalCertificate:(nonnull MTRCertificateDERBytes)operationalCertificate intermediateCertificate:(MTRCertificateDERBytes _Nullable)intermediateCertificate rootCertificate:(nonnull MTRCertificateDERBytes)rootCertificate;
@property (readonly, copy, nonatomic) MTRCertificateDERBytes _Nonnull rootCertificate API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2))
@interface MTRXPCDeviceControllerParameters : MTRDeviceControllerAbstractParameters
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithXPCConnectionBlock:(nonnull NSXPCConnection * _Nonnull (^)(void))xpcConnectionBlock uniqueIdentifier:(nonnull NSUUID *)uniqueIdentifier __attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), macos(26.0), watchos(26.0), tvos(26.0));
- (nonnull instancetype)initWithXPConnectionBlock:(nonnull NSXPCConnection * _Nonnull (^)(void))xpcConnectionBlock uniqueIdentifier:(nonnull NSUUID *)uniqueIdentifier __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(18.2, 26.0), macos(15.2, 26.0), watchos(11.2, 26.0), tvos(18.2, 26.0));
@property (readonly, retain, atomic) NSUUID * _Nonnull uniqueIdentifier API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2));
@property (readonly, nonatomic, strong) NSXPCConnection * _Nonnull (^ _Nonnull xpcConnectionBlock)(void) API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2));
@end

#ifdef __cplusplus
}
#endif
