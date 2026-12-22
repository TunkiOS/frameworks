#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.5), macos(13.4), watchos(9.5), tvos(16.5))
@interface MTRFabricInfo : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSData * _Nonnull rootPublicKey;
@property (readonly, nonatomic) NSNumber * _Nonnull vendorID;
@property (readonly, nonatomic) NSNumber * _Nonnull fabricID;
@property (readonly, nonatomic) NSNumber * _Nonnull nodeID;
@property (readonly, nonatomic) NSString * _Nonnull label;
@property (readonly, nonatomic, nullable) MTRCertificateDERBytes rootCertificate;
@property (readonly, nonatomic, nullable) MTRCertificateTLVBytes rootCertificateTLV;
@property (readonly, nonatomic, nullable) MTRCertificateDERBytes intermediateCertificate;
@property (readonly, nonatomic, nullable) MTRCertificateTLVBytes intermediateCertificateTLV;
@property (readonly, nonatomic, nullable) MTRCertificateDERBytes operationalCertificate;
@property (readonly, nonatomic, nullable) MTRCertificateTLVBytes operationalCertificateTLV;
@property (readonly, nonatomic) NSNumber * _Nonnull fabricIndex;
@end

#ifdef __cplusplus
}
#endif
