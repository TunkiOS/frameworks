#pragma once
#include <os/availability.h>
#import <BackgroundAssets/BADownloadManager.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What the main object of an extension does if packs are downloaded for it.
API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@protocol BAManagedDownloaderExtension <BADownloaderExtension>
@optional
/// Whether to download a pack. All are downloaded without this method.
- (BOOL)shouldDownloadAssetPack:(nonnull BAAssetPack *)assetPack;
@end

#ifdef __cplusplus
}
#endif
