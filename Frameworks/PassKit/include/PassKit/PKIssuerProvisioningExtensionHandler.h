#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class PKIssuerProvisioningExtensionStatus;
@class PKIssuerProvisioningExtensionPassEntry;
@class PKAddPaymentPassRequestConfiguration;
@class PKAddPaymentPassRequest;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos, macos)
@interface PKIssuerProvisioningExtensionHandler : NSObject
- (void)statusWithCompletion:(nonnull void (^)(PKIssuerProvisioningExtensionStatus * _Nonnull))completion;
- (void)passEntriesWithCompletion:(nonnull void (^)(NSArray<PKIssuerProvisioningExtensionPassEntry *> * _Nonnull))completion;
- (void)remotePassEntriesWithCompletion:(nonnull void (^)(NSArray<PKIssuerProvisioningExtensionPassEntry *> * _Nonnull))completion;
- (void)generateAddPaymentPassRequestForPassEntryWithIdentifier:(nonnull NSString *)identifier configuration:(nonnull PKAddPaymentPassRequestConfiguration *)configuration certificateChain:(nonnull NSArray<NSData *> *)certificates nonce:(nonnull NSData *)nonce nonceSignature:(nonnull NSData *)nonceSignature completionHandler:(nonnull void (^)(PKAddPaymentPassRequest * _Nullable))completion __attribute__((swift_name("generateAddPaymentPassRequestForPassEntryWithIdentifier(_:configuration:certificateChain:nonce:nonceSignature:completionHandler:)")));
@end

#ifdef __cplusplus
}
#endif
