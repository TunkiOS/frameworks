#pragma once
#include <os/availability.h>
#import <BackgroundAssets/BackgroundAssets.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A download from a URL.
API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos)
@interface BAURLDownload : BADownload <NSCopying>
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes a download of a file of a size, which isn't essential.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier request:(nonnull NSURLRequest *)request fileSize:(NSUInteger)fileSize applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier API_AVAILABLE(macos(13.3), ios(16.4), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
/// Makes a download of a file of a size, essential or not.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier request:(nonnull NSURLRequest *)request essential:(BOOL)essential fileSize:(NSUInteger)fileSize applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier priority:(BADownloaderPriority)priority __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(13.3), ios(16.4), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos);
/// Makes a download with the usual priority.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier request:(nonnull NSURLRequest *)request applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3)) API_UNAVAILABLE(tvos, watchos, visionos);
/// Makes a download with a priority.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier request:(nonnull NSURLRequest *)request applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier priority:(BADownloaderPriority)priority API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3)) API_UNAVAILABLE(tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
