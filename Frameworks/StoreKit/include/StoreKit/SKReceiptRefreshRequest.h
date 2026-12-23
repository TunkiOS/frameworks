#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/SKRequest.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Asks for the program's receipt.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKReceiptRefreshRequest : SKRequest {
@private
    NSDictionary *_properties;
}
/// Asks for a receipt, with properties only for testing.
- (nonnull instancetype)initWithReceiptProperties:(nullable NSDictionary<NSString *,id> *)properties;
/// The properties for testing.
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *receiptProperties;
@end

/// Ends the program, and says that its receipt isn't valid.
__attribute__((visibility("default"))) extern void SKTerminateForInvalidReceipt(void) API_AVAILABLE(ios(7.1), macos(10.14), watchos(6.2), visionos(1.0));
/// Whether the receipt for testing has expired.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SKReceiptPropertyIsExpired API_DEPRECATED("No longer supported.", ios(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Whether the receipt for testing was revoked.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SKReceiptPropertyIsRevoked API_DEPRECATED("No longer supported.", ios(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Whether the receipt for testing is of an organization.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SKReceiptPropertyIsVolumePurchase API_DEPRECATED("No longer supported.", ios(7.0, 18.0), macos(10.9, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));

#ifdef __cplusplus
}
#endif
