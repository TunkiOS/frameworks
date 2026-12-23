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

/// How far a download is.
enum API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos) SKDownloadState : NSInteger {
    /// It hasn't started.
    SKDownloadStateWaiting,
    /// It is going on.
    SKDownloadStateActive,
    /// It was stopped for now.
    SKDownloadStatePaused,
    /// The files are here.
    SKDownloadStateFinished,
    /// It failed.
    SKDownloadStateFailed,
    /// It was stopped for good.
    SKDownloadStateCancelled
};
/// The time that is left isn't known.
__attribute__((visibility("default"))) extern NSTimeInterval SKDownloadTimeRemainingUnknown API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.14, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);

/// Files that belong to a product, kept by the store.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos)
@interface SKDownload : NSObject {
@private
    id _internal;
}
/// How far the download is.
@property (readonly, nonatomic) SKDownloadState state API_DEPRECATED("No longer supported.", ios(12.0, 16.0), macos(10.8, 13.0), tvos(12.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// How far the download is, under its older name.
@property (readonly, nonatomic) SKDownloadState downloadState API_DEPRECATED("No longer supported.", ios(6.0, 12.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// How many bytes there are, as an object.
@property (readonly, copy, nonatomic) NSNumber *contentLength API_DEPRECATED("No longer supported.", macos(10.8, 10.15)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// How many bytes there are.
@property (readonly, nonatomic) long long expectedContentLength API_DEPRECATED("No longer supported.", ios(13.0, 16.0), macos(10.15, 13.0), tvos(13.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// The product that the files belong to.
@property (readonly, nonatomic) NSString *contentIdentifier API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// Where the files are, once they are here.
@property (readonly, nonatomic, nullable) NSURL *contentURL API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// The version of the files.
@property (readonly, nonatomic) NSString *contentVersion API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// Why it failed.
@property (readonly, nonatomic, nullable) NSError *error API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// How much is here, from 0 to 1.
@property (readonly, nonatomic) float progress API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// How many seconds are left, or a negative number.
@property (readonly, nonatomic) NSTimeInterval timeRemaining API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.8, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// The payment that the files belong to.
@property (readonly, nonatomic) SKPaymentTransaction *transaction API_DEPRECATED("No longer supported.", ios(6.0, 16.0), macos(10.11, 13.0), tvos(9.0, 16.0), watchos(6.2, 9.0)) API_UNAVAILABLE(visionos);
/// Where the files of a product are, or nil if they aren't here.
+ (nullable NSURL *)contentURLForProductID:(nonnull NSString *)productID API_DEPRECATED("No longer supported.", macos(10.8, 13.0), macCatalyst(13.0, 16.0)) API_UNAVAILABLE(visionos, ios, tvos, watchos);
/// Deletes the files of a product.
+ (void)deleteContentForProductID:(nonnull NSString *)productID API_DEPRECATED("No longer supported.", macos(10.8, 13.0), macCatalyst(13.0, 16.0)) API_UNAVAILABLE(visionos, ios, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
