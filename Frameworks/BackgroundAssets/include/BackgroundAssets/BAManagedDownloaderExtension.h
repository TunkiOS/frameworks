#pragma once
#include <os/availability.h>
#import <BackgroundAssets/BADownloadManager.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@protocol BAManagedDownloaderExtension <BADownloaderExtension>
@optional
- (BOOL)shouldDownloadAssetPack:(nonnull BAAssetPack *)assetPack;
@end

#ifdef __cplusplus
}
#endif
