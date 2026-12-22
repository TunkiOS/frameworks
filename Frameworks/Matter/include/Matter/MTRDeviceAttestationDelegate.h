#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRCertificates.h>
#import <Matter/MTRDefines.h>

@class MTRDeviceController;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDeviceAttestationDeviceInfo : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, nullable) NSNumber *vendorID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (readonly, nonatomic, nullable) NSNumber *productID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (readonly, nonatomic) NSNumber * _Nonnull basicInformationVendorID API_AVAILABLE(ios(16.6), macos(13.5), tvos(16.6), watchos(9.6));
@property (readonly, nonatomic) NSNumber * _Nonnull basicInformationProductID API_AVAILABLE(ios(16.6), macos(13.5), tvos(16.6), watchos(9.6));
@property (readonly, nonatomic) MTRCertificateDERBytes _Nonnull dacCertificate;
@property (readonly, nonatomic) MTRCertificateDERBytes _Nonnull dacPAICertificate;
@property (readonly, nonatomic, nullable) NSData *certificateDeclaration API_DEPRECATED("No longer supported.", ios(16.1, 26.1), macos(13.0, 26.1), tvos(16.1, 26.1), watchos(9.1, 26.1));
@property (readonly, copy, nonatomic) NSData * _Nonnull attestationChallenge API_AVAILABLE(ios(26.1), macos(26.1), tvos(26.1), watchos(26.1));
@property (readonly, copy, nonatomic) NSData * _Nonnull attestationNonce API_AVAILABLE(ios(26.1), macos(26.1), tvos(26.1), watchos(26.1));
@property (readonly, copy, nonatomic) MTRTLVBytes _Nonnull elementsTLV API_AVAILABLE(ios(26.1), macos(26.1), tvos(26.1), watchos(26.1));
@property (readonly, copy, nonatomic, nullable) NSData *certificationDeclaration API_AVAILABLE(ios(26.1), macos(26.1), tvos(26.1), watchos(26.1));
@property (readonly, copy, nonatomic) NSData * _Nonnull elementsSignature API_AVAILABLE(ios(26.1), macos(26.1), tvos(26.1), watchos(26.1));
@end

@protocol MTRDeviceAttestationDelegate <NSObject>
@optional
- (void)deviceAttestationCompletedForController:(nonnull MTRDeviceController *)controller opaqueDeviceHandle:(nonnull void *)opaqueDeviceHandle attestationDeviceInfo:(nonnull MTRDeviceAttestationDeviceInfo *)attestationDeviceInfo error:(NSError * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)deviceAttestationFailedForController:(nonnull MTRDeviceController *)controller opaqueDeviceHandle:(nonnull void *)opaqueDeviceHandle error:(NSError * _Nonnull)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)deviceAttestation:(nonnull MTRDeviceController *)controller completedForDevice:(nonnull void *)device attestationDeviceInfo:(nonnull MTRDeviceAttestationDeviceInfo *)attestationDeviceInfo error:(NSError * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (void)deviceAttestation:(nonnull MTRDeviceController *)controller failedForDevice:(nonnull void *)device error:(NSError * _Nonnull)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
@end

#ifdef __cplusplus
}
#endif
