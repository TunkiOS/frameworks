#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An ad that the user sees.
__attribute__((visibility("default"))) API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(macos, watchos, visionos, tvos)
@interface SKAdImpression : NSObject
/// The program that shows the ad.
@property (nonatomic, strong) NSNumber * _Nonnull sourceAppStoreItemIdentifier;
/// The program that the ad is for.
@property (nonatomic, strong) NSNumber * _Nonnull advertisedAppStoreItemIdentifier;
/// The ad network.
@property (nonatomic, strong) NSString * _Nonnull adNetworkIdentifier;
/// The campaign, from 1 to 100.
@property (nonatomic, strong) NSNumber * _Nonnull adCampaignIdentifier;
/// The number that the ad network gave the ad, of up to four digits.
@property (nonatomic, strong) NSNumber *sourceIdentifier API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
/// What tells this showing of the ad from all others.
@property (nonatomic, strong) NSString * _Nonnull adImpressionIdentifier;
/// What kind of ad it is.
@property (nonatomic, strong, nullable) NSString *adType;
/// What it is about.
@property (nonatomic, strong, nullable) NSString *adDescription;
/// Who pays for it.
@property (nonatomic, strong, nullable) NSString *adPurchaserName;
/// When it was signed, in milliseconds.
@property (nonatomic, strong) NSNumber * _Nonnull timestamp;
/// The signature of the ad network.
@property (nonatomic, strong) NSString * _Nonnull signature;
/// The version of the ad network's rules.
@property (nonatomic, strong) NSString * _Nonnull version;
@end

#ifdef __cplusplus
}
#endif
