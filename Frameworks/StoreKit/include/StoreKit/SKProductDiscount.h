#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

@class SKProductSubscriptionPeriod;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SKProductDiscountPaymentMode : NSUInteger;
typedef enum SKProductDiscountPaymentMode SKProductDiscountPaymentMode;

/// How an offer is paid.
enum __attribute__((swift_name("SKProductDiscount.PaymentMode"))) API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0)) SKProductDiscountPaymentMode : NSUInteger {
    /// Each time.
    SKProductDiscountPaymentModePayAsYouGo,
    /// All at once.
    SKProductDiscountPaymentModePayUpFront,
    /// Not at all.
    SKProductDiscountPaymentModeFreeTrial
};
enum __attribute__((enum_extensibility(open))) SKProductDiscountType : NSUInteger;
typedef enum SKProductDiscountType SKProductDiscountType;

/// Who an offer is for.
enum __attribute__((swift_name("SKProductDiscount.Type"))) API_DEPRECATED("No longer supported.", ios(12.2, 18.0), macos(10.14.4, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0)) SKProductDiscountType : NSUInteger {
    /// Those who subscribe for the first time.
    SKProductDiscountTypeIntroductory,
    /// Those who have or had the subscription.
    SKProductDiscountTypeSubscription
};

/// An offer for a subscription.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKProductDiscount : NSObject {
@private
    id _internal;
}
/// What it costs.
@property (readonly, nonatomic) NSDecimalNumber * _Nonnull price API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// How to write the price.
@property (readonly, nonatomic) NSLocale * _Nonnull priceLocale API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Which offer of the product it is.
@property (readonly, nonatomic, nullable) NSString *identifier API_DEPRECATED("No longer supported.", ios(12.2, 18.0), macos(10.14.4, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// How long each period is.
@property (readonly, nonatomic) SKProductSubscriptionPeriod * _Nonnull subscriptionPeriod API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// How many periods it lasts.
@property (readonly, nonatomic) NSUInteger numberOfPeriods API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// How it is paid.
@property (readonly, nonatomic) SKProductDiscountPaymentMode paymentMode API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Who it is for.
@property (readonly, nonatomic) SKProductDiscountType type API_DEPRECATED("No longer supported.", ios(12.2, 18.0), macos(10.14.4, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@end

#ifdef __cplusplus
}
#endif
