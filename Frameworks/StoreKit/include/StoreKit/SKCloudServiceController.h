#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SKCloudServiceAuthorizationStatus : NSInteger;
typedef enum SKCloudServiceAuthorizationStatus SKCloudServiceAuthorizationStatus;

enum API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(visionos) SKCloudServiceAuthorizationStatus : NSInteger {
    SKCloudServiceAuthorizationStatusNotDetermined,
    SKCloudServiceAuthorizationStatusDenied,
    SKCloudServiceAuthorizationStatusRestricted,
    SKCloudServiceAuthorizationStatusAuthorized
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SKCloudServiceCapability : NSUInteger;
typedef enum SKCloudServiceCapability SKCloudServiceCapability;

enum API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(visionos) SKCloudServiceCapability : NSUInteger {
    SKCloudServiceCapabilityNone = 0,
    SKCloudServiceCapabilityMusicCatalogPlayback = 1 << 0,
    SKCloudServiceCapabilityMusicCatalogSubscriptionEligible API_DEPRECATED("No longer supported.", ios(10.1, 18.0), tvos(10.1, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) = 1 << 1,
    SKCloudServiceCapabilityAddToCloudMusicLibrary = 1 << 8
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(visionos)
@interface SKCloudServiceController : NSObject
+ (SKCloudServiceAuthorizationStatus)authorizationStatus API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0));
+ (void)requestAuthorization:(nonnull void (^)(SKCloudServiceAuthorizationStatus))completionHandler API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0));
- (void)requestCapabilitiesWithCompletionHandler:(nonnull void (^)(SKCloudServiceCapability, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0));
- (void)requestStorefrontCountryCodeWithCompletionHandler:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(13.1, 18.0), tvos(11.0, 18.0), watchos(7.0, 11.0));
- (void)requestStorefrontIdentifierWithCompletionHandler:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0));
- (void)requestUserTokenForDeveloperToken:(nonnull NSString *)developerToken completionHandler:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(11.0, 18.0), tvos(11.0, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0));
- (void)requestPersonalizationTokenForClientToken:(nonnull NSString *)clientToken withCompletionHandler:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(10.3, 11.0), tvos(10.3, 11.0)) API_UNAVAILABLE(watchos, macos, macCatalyst);
@end

__attribute__((visibility("default"))) extern const NSNotificationName SKCloudServiceCapabilitiesDidChangeNotification API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(visionos);
__attribute__((visibility("default"))) extern const NSNotificationName SKStorefrontCountryCodeDidChangeNotification API_DEPRECATED("No longer supported.", ios(11.0, 18.0), tvos(11.0, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(visionos);
__attribute__((visibility("default"))) extern const NSNotificationName SKStorefrontIdentifierDidChangeNotification API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(visionos);

#ifdef __cplusplus
}
#endif
