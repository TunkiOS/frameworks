#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>
#import <StoreKit/SKAdImpression.h>

/// How good an install turned out, in three steps.
typedef NSString *SKAdNetworkCoarseConversionValue __attribute__((swift_wrapper(enum))) __attribute__((swift_name("SKAdNetwork.CoarseConversionValue"))) API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, watchos, visionos, tvos);

#ifdef __cplusplus
extern "C" {
#endif

/// Very good.
__attribute__((visibility("default"))) extern const SKAdNetworkCoarseConversionValue SKAdNetworkCoarseConversionValueHigh API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
/// Good.
__attribute__((visibility("default"))) extern const SKAdNetworkCoarseConversionValue SKAdNetworkCoarseConversionValueMedium API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
/// Not so good.
__attribute__((visibility("default"))) extern const SKAdNetworkCoarseConversionValue SKAdNetworkCoarseConversionValueLow API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, watchos, visionos, tvos);

/// Counts installs that ads led to, without saying who installed.
__attribute__((visibility("default"))) API_AVAILABLE(ios(11.3)) API_UNAVAILABLE(macos, watchos, visionos, tvos)
@interface SKAdNetwork : NSObject
/// An ad is being shown.
+ (void)startImpression:(nonnull SKAdImpression *)impression completionHandler:(nullable void (^)(NSError * _Nullable))completion __attribute__((swift_name("startImpression(_:completionHandler:)"))) API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
/// An ad is no longer shown.
+ (void)endImpression:(nonnull SKAdImpression *)impression completionHandler:(nullable void (^)(NSError * _Nullable))completion __attribute__((swift_name("endImpression(_:completionHandler:)"))) API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
/// Says that the program was opened after an install. The methods below do so too.
+ (void)registerAppForAdNetworkAttribution API_DEPRECATED("No longer supported.", ios(11.3, 15.4)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
/// Says how good the install turned out, from 0 to 63.
+ (void)updateConversionValue:(NSInteger)conversionValue API_DEPRECATED("No longer supported.", ios(14.0, 15.4)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
/// Says how good the install turned out, from 0 to 63.
+ (void)updatePostbackConversionValue:(NSInteger)conversionValue completionHandler:(nullable void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(15.4)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
/// Says how good the install turned out, as a number and in three steps.
+ (void)updatePostbackConversionValue:(NSInteger)fineValue coarseValue:(nonnull SKAdNetworkCoarseConversionValue)coarseValue completionHandler:(nullable void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
/// Says how good the install turned out, and whether that is the last word for now.
+ (void)updatePostbackConversionValue:(NSInteger)fineValue coarseValue:(nonnull SKAdNetworkCoarseConversionValue)coarseValue lockWindow:(BOOL)lockWindow completionHandler:(nullable void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
@end

/// The signature of the ad network.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterAdNetworkAttributionSignature API_AVAILABLE(ios(11.3)) API_UNAVAILABLE(macos, watchos, visionos);
/// The campaign that the ad belongs to.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterAdNetworkCampaignIdentifier API_AVAILABLE(ios(11.3)) API_UNAVAILABLE(macos, watchos, visionos);
/// The number that the ad network gave the ad, of up to four digits.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterAdNetworkSourceIdentifier API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, watchos, visionos);
/// The ad network.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterAdNetworkIdentifier API_AVAILABLE(ios(11.3)) API_UNAVAILABLE(macos, watchos, visionos);
/// What makes the ad's signature different from all others.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterAdNetworkNonce API_AVAILABLE(ios(11.3)) API_UNAVAILABLE(macos, watchos, visionos);
/// When the ad was shown, in milliseconds.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterAdNetworkTimestamp API_AVAILABLE(ios(11.3)) API_UNAVAILABLE(macos, watchos, visionos);
/// The program that showed the ad.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterAdNetworkSourceAppStoreIdentifier API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// The version of the ad network's rules.
__attribute__((visibility("default"))) extern NSString *const SKStoreProductParameterAdNetworkVersion API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, visionos);

#ifdef __cplusplus
}
#endif
