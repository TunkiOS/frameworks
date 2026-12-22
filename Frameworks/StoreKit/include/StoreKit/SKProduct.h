#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

@class SKProductDiscount;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SKProductPeriodUnit : NSUInteger;
typedef enum SKProductPeriodUnit SKProductPeriodUnit;

/// What a time is measured in.
enum __attribute__((swift_name("SKProduct.PeriodUnit"))) API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0)) SKProductPeriodUnit : NSUInteger {
    /// Days.
    SKProductPeriodUnitDay,
    /// Weeks.
    SKProductPeriodUnitWeek,
    /// Months.
    SKProductPeriodUnitMonth,
    /// Years.
    SKProductPeriodUnitYear
};

/// How long a subscription lasts before it is paid again.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKProductSubscriptionPeriod : NSObject {
@private
    id _internal;
}
/// How many units.
@property (readonly, nonatomic) NSUInteger numberOfUnits;
/// What the time is measured in.
@property (readonly, nonatomic) SKProductPeriodUnit unit;
@end

/// Something that can be bought.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKProduct : NSObject {
@private
    id _internal;
}
/// What it is.
@property (readonly, nonatomic) NSString * _Nonnull localizedDescription API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Its name.
@property (readonly, nonatomic) NSString * _Nonnull localizedTitle API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// What it costs.
@property (readonly, nonatomic) NSDecimalNumber * _Nonnull price API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// How to write the price.
@property (readonly, nonatomic) NSLocale * _Nonnull priceLocale API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// What the program knows it by.
@property (readonly, nonatomic) NSString * _Nonnull productIdentifier API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Whether the store has files for it.
@property (readonly, nonatomic) BOOL isDownloadable API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.15, 13.0), watchos(6.2, 9.0), visionos(1.0, 2.0));
/// Whether the store has files for it, under its older name.
@property (readonly, nonatomic) BOOL downloadable API_DEPRECATED("No longer supported.", macos(10.8, 10.15)) API_UNAVAILABLE(ios, watchos, visionos);
/// Whether the user's family can have it too.
@property (readonly, nonatomic) BOOL isFamilyShareable API_DEPRECATED("No longer supported.", ios(14.0, 18.0), macos(11.0, 15.0), watchos(7.0, 11.0), visionos(1.0, 2.0));
/// How many bytes each file has, under its older name.
@property (readonly, nonatomic) NSArray<NSNumber *> *contentLengths API_DEPRECATED("No longer supported.", macos(10.8, 10.14)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// How many bytes each file has.
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull downloadContentLengths API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.14, 13.0), watchos(6.2, 9.0), visionos(1.0, 2.0));
/// The version of the files, under its older name.
@property (readonly, nonatomic) NSString *contentVersion API_DEPRECATED("No longer supported.", macos(10.8, 10.14)) API_UNAVAILABLE(visionos);
/// The version of the files.
@property (readonly, nonatomic) NSString * _Nonnull downloadContentVersion API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.14, 13.0), watchos(6.2, 9.0), visionos(1.0, 2.0));
/// How long it lasts before it is paid again.
@property (readonly, nonatomic, nullable) SKProductSubscriptionPeriod *subscriptionPeriod API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// The offer for those who subscribe for the first time.
@property (readonly, nonatomic, nullable) SKProductDiscount *introductoryPrice API_DEPRECATED("No longer supported.", ios(11.2, 18.0), macos(10.13.2, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// The group of subscriptions, of which one can have only one.
@property (readonly, nonatomic, nullable) NSString *subscriptionGroupIdentifier API_DEPRECATED("No longer supported.", ios(12.0, 18.0), macos(10.14, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
/// Other offers.
@property (readonly, nonatomic) NSArray<SKProductDiscount *> * _Nonnull discounts API_DEPRECATED("No longer supported.", ios(12.2, 18.0), macos(10.14.4, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0));
@end

#ifdef __cplusplus
}
#endif
