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

enum __attribute__((swift_name("SKProductDiscount.PaymentMode"))) API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0)) SKProductDiscountPaymentMode : NSUInteger {
    SKProductDiscountPaymentModePayAsYouGo,
    SKProductDiscountPaymentModePayUpFront,
    SKProductDiscountPaymentModeFreeTrial
};
enum __attribute__((enum_extensibility(open))) SKProductDiscountType : NSUInteger;
typedef enum SKProductDiscountType SKProductDiscountType;

enum __attribute__((swift_name("SKProductDiscount.Type"))) API_DEPRECATED("No longer supported.", ios(12.2, 18.0), macos(10.14.4, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0)) SKProductDiscountType : NSUInteger {
    SKProductDiscountTypeIntroductory,
    SKProductDiscountTypeSubscription
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKProductDiscount : NSObject {
@private
    id _internal;
}
@property (readonly, nonatomic) NSDecimalNumber * _Nonnull price API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readonly, nonatomic) NSLocale * _Nonnull priceLocale API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readonly, nonatomic, nullable) NSString *identifier API_DEPRECATED("No longer supported.", ios(12.2, 18.0), macos(10.14.4, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readonly, nonatomic) SKProductSubscriptionPeriod * _Nonnull subscriptionPeriod API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readonly, nonatomic) NSUInteger numberOfPeriods API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readonly, nonatomic) SKProductDiscountPaymentMode paymentMode API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@property (readonly, nonatomic) SKProductDiscountType type API_DEPRECATED("No longer supported.", ios(12.2, 18.0), macos(10.14.4, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@end

#ifdef __cplusplus
}
#endif
