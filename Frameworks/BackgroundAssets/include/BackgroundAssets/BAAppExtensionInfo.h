#pragma once
#include <os/availability.h>
#import <BackgroundAssets/BackgroundAssets.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), ios(16.1), visionos(2.4), tvos(18.4)) API_UNAVAILABLE(watchos)
@interface BAAppExtensionInfo : NSObject <NSSecureCoding>
@property (readonly, strong, nullable) NSNumber *restrictedDownloadSizeRemaining __attribute__((swift_private));
@property (readonly, strong, nullable) NSNumber *restrictedEssentialDownloadSizeRemaining __attribute__((swift_private)) API_AVAILABLE(ios(16.4), macos(13.3), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
