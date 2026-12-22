#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/SKRequest.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKReceiptRefreshRequest : SKRequest {
@private
    NSDictionary *_properties;
}
- (nonnull instancetype)initWithReceiptProperties:(nullable NSDictionary<NSString *,id> *)properties;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *receiptProperties;
@end

__attribute__((visibility("default"))) extern void SKTerminateForInvalidReceipt(void) API_AVAILABLE(ios(7.1), macos(10.14), watchos(6.2), visionos(1.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull SKReceiptPropertyIsExpired API_DEPRECATED("No longer supported.", ios(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull SKReceiptPropertyIsRevoked API_DEPRECATED("No longer supported.", ios(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull SKReceiptPropertyIsVolumePurchase API_DEPRECATED("No longer supported.", ios(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));

#ifdef __cplusplus
}
#endif
