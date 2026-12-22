#pragma once
#include <os/availability.h>
#import <Security/Security.h>
#import <Virtualization/VZEFISignature.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0)) __attribute__((swift_private))
@interface VZEFISignatureX509Certificate : VZEFISignature
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCertificate:(nonnull SecCertificateRef)certificate __attribute__((objc_designated_initializer));
@property (readonly) SecCertificateRef _Nonnull certificate;
@end

#ifdef __cplusplus
}
#endif
