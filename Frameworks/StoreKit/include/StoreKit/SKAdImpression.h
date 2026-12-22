#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(macos, watchos, visionos, tvos)
@interface SKAdImpression : NSObject
@property (nonatomic, strong) NSNumber * _Nonnull sourceAppStoreItemIdentifier;
@property (nonatomic, strong) NSNumber * _Nonnull advertisedAppStoreItemIdentifier;
@property (nonatomic, strong) NSString * _Nonnull adNetworkIdentifier;
@property (nonatomic, strong) NSNumber * _Nonnull adCampaignIdentifier;
@property (nonatomic, strong) NSNumber *sourceIdentifier API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@property (nonatomic, strong) NSString * _Nonnull adImpressionIdentifier;
@property (nonatomic, strong, nullable) NSString *adType;
@property (nonatomic, strong, nullable) NSString *adDescription;
@property (nonatomic, strong, nullable) NSString *adPurchaserName;
@property (nonatomic, strong) NSNumber * _Nonnull timestamp;
@property (nonatomic, strong) NSString * _Nonnull signature;
@property (nonatomic, strong) NSString * _Nonnull version;
@end

#ifdef __cplusplus
}
#endif
