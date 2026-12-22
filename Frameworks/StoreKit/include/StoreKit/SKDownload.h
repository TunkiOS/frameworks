#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

@class SKPaymentTransaction;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(closed))) SKDownloadState : NSInteger;
typedef enum SKDownloadState SKDownloadState;

enum API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos) SKDownloadState : NSInteger {
    SKDownloadStateWaiting,
    SKDownloadStateActive,
    SKDownloadStatePaused,
    SKDownloadStateFinished,
    SKDownloadStateFailed,
    SKDownloadStateCancelled
};
__attribute__((visibility("default"))) extern NSTimeInterval SKDownloadTimeRemainingUnknown API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.14, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos)
@interface SKDownload : NSObject {
@private
    id _internal;
}
@property (readonly, nonatomic) SKDownloadState state API_DEPRECATED("No longer supported.", ios(12.0, 16.0), macos(10.8, 13.0), tvos(12.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) SKDownloadState downloadState API_DEPRECATED("No longer supported.", ios(6.0, 12.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (readonly, copy, nonatomic) NSNumber *contentLength API_DEPRECATED("No longer supported.", macos(10.8, 10.15)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readonly, nonatomic) long long expectedContentLength API_DEPRECATED("No longer supported.", ios(13.0, 16.0), macos(10.15, 13.0), tvos(13.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) NSString *contentIdentifier API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic, nullable) NSURL *contentURL API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) NSString *contentVersion API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic, nullable) NSError *error API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) float progress API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) NSTimeInterval timeRemaining API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) SKPaymentTransaction *transaction API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.11, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
+ (nullable NSURL *)contentURLForProductID:(nonnull NSString *)productID API_DEPRECATED("No longer supported.", macos(10.8, 13.0), macCatalyst(13.0, 16.0)) API_UNAVAILABLE(visionos, ios, tvos, watchos);
+ (void)deleteContentForProductID:(nonnull NSString *)productID API_DEPRECATED("No longer supported.", macos(10.8, 13.0), macCatalyst(13.0, 16.0)) API_UNAVAILABLE(visionos, ios, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
