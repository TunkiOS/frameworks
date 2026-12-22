#pragma once
#include <os/availability.h>
#import <PassKit/PKIssuerProvisioningExtensionPassEntry.h>

@class PKAddPaymentPassRequestConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface PKIssuerProvisioningExtensionPaymentPassEntry : PKIssuerProvisioningExtensionPassEntry
- (nullable instancetype)initWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title art:(nonnull CGImageRef)art addRequestConfiguration:(nonnull PKAddPaymentPassRequestConfiguration *)configuration __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(identifier:title:art:addRequestConfiguration:)")));
@property (readonly, nonatomic) PKAddPaymentPassRequestConfiguration * _Nonnull addRequestConfiguration;
@end

#ifdef __cplusplus
}
#endif
