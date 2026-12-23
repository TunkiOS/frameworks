#pragma once
#include <os/availability.h>
#import <BackgroundAssets/BackgroundAssets.h>

#ifdef __cplusplus
extern "C" {
#endif

/// How much the extension may still download.
API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos)
@interface BAAppExtensionInfo : NSObject <NSSecureCoding>
/// The bytes that may still be downloaded before the program is opened for the first time, or nil if there is no limit.
@property (readonly, strong, nullable) NSNumber *restrictedDownloadSizeRemaining __attribute__((swift_private));
/// The bytes of essential files that may still be downloaded before the program is opened for the first time, or nil if there is
/// no limit.
@property (readonly, strong, nullable) NSNumber *restrictedEssentialDownloadSizeRemaining __attribute__((swift_private)) API_AVAILABLE(ios(16.4), macos(13.3), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
