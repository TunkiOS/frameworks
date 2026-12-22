#pragma once
#include <os/availability.h>
#include <BackgroundAssets/BAAssetPack.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// Follows the downloads of packs.
API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@protocol BAManagedAssetPackDownloadDelegate <NSObject>
@optional
/// It has started.
- (void)downloadOfAssetPackBegan:(nonnull BAAssetPack *)assetPack;
/// It has stopped for now.
- (void)downloadOfAssetPackPaused:(nonnull BAAssetPack *)assetPack;
/// More of the pack is here.
- (void)downloadOfAssetPack:(nonnull BAAssetPack *)assetPack hasProgress:(nonnull NSProgress *)progress;
/// The pack is here.
- (void)downloadOfAssetPackFinished:(nonnull BAAssetPack *)assetPack;
/// It failed.
- (void)downloadOfAssetPack:(nonnull BAAssetPack *)assetPack failedWithError:(nonnull NSError *)error;
@end

#endif

#ifdef __cplusplus
}
#endif
