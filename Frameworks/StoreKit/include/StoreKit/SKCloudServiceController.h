#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SKCloudServiceAuthorizationStatus : NSInteger;
typedef enum SKCloudServiceAuthorizationStatus SKCloudServiceAuthorizationStatus;

/// Whether the program may use the user's music.
enum API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(visionos) SKCloudServiceAuthorizationStatus : NSInteger {
    /// The user hasn't been asked.
    SKCloudServiceAuthorizationStatusNotDetermined,
    /// The user said no.
    SKCloudServiceAuthorizationStatusDenied,
    /// The user can't allow it.
    SKCloudServiceAuthorizationStatusRestricted,
    /// The user said yes.
    SKCloudServiceAuthorizationStatusAuthorized
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SKCloudServiceCapability : NSUInteger;
typedef enum SKCloudServiceCapability SKCloudServiceCapability;

/// What the user can do with Apple Music.
enum API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(visionos) SKCloudServiceCapability : NSUInteger {
    /// Nothing.
    SKCloudServiceCapabilityNone = 0,
    /// Play anything in the catalog.
    SKCloudServiceCapabilityMusicCatalogPlayback = 1 << 0,
    /// Subscribe.
    SKCloudServiceCapabilityMusicCatalogSubscriptionEligible API_DEPRECATED("No longer supported.", ios(10.1, 18.0), tvos(10.1, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) = 1 << 1,
    /// Add music to a library in the cloud.
    SKCloudServiceCapabilityAddToCloudMusicLibrary = 1 << 8
};

/// Finds what the user can do with Apple Music.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(visionos)
@interface SKCloudServiceController : NSObject
/// Whether the program may use the user's music.
+ (SKCloudServiceAuthorizationStatus)authorizationStatus API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0));
/// Asks the user, unless that was done before.
+ (void)requestAuthorization:(nonnull void (^)(SKCloudServiceAuthorizationStatus))completionHandler API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0));
/// Finds what the user can do.
- (void)requestCapabilitiesWithCompletionHandler:(nonnull void (^)(SKCloudServiceCapability, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0));
/// Finds the country of the user's store.
- (void)requestStorefrontCountryCodeWithCompletionHandler:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(11.0, 15.0), macCatalyst(13.1, 18.0), tvos(11.0, 18.0), watchos(7.0, 11.0));
/// Finds the number of the user's store.
- (void)requestStorefrontIdentifierWithCompletionHandler:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0));
/// Gets a token that stands for the user, in exchange for the developer's.
- (void)requestUserTokenForDeveloperToken:(nonnull NSString *)developerToken completionHandler:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(11.0, 18.0), tvos(11.0, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0));
/// The older way to get a token that stands for the user.
- (void)requestPersonalizationTokenForClientToken:(nonnull NSString *)clientToken withCompletionHandler:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(10.3, 11.0), tvos(10.3, 11.0)) API_UNAVAILABLE(watchos, macos, macCatalyst);
@end

/// What the user can do with Apple Music has changed.
__attribute__((visibility("default"))) extern const NSNotificationName SKCloudServiceCapabilitiesDidChangeNotification API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(visionos);
/// The country of the user's store has changed.
__attribute__((visibility("default"))) extern const NSNotificationName SKStorefrontCountryCodeDidChangeNotification API_DEPRECATED("No longer supported.", ios(11.0, 18.0), tvos(11.0, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(visionos);
/// The user's store has changed.
__attribute__((visibility("default"))) extern const NSNotificationName SKStorefrontIdentifierDidChangeNotification API_DEPRECATED("No longer supported.", ios(9.3, 18.0), tvos(9.3, 18.0), watchos(7.0, 11.0), macos(11.0, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(visionos);

#ifdef __cplusplus
}
#endif
