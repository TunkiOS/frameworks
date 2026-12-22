#pragma once
#include <os/availability.h>
#include <BackgroundAssets/BAAssetPack.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@protocol BAManagedAssetPackDownloadDelegate <NSObject>
@optional
- (void)downloadOfAssetPackBegan:(nonnull BAAssetPack *)assetPack;
- (void)downloadOfAssetPackPaused:(nonnull BAAssetPack *)assetPack;
- (void)downloadOfAssetPack:(nonnull BAAssetPack *)assetPack hasProgress:(nonnull NSProgress *)progress;
- (void)downloadOfAssetPackFinished:(nonnull BAAssetPack *)assetPack;
- (void)downloadOfAssetPack:(nonnull BAAssetPack *)assetPack failedWithError:(nonnull NSError *)error;
@end

#endif

#ifdef __cplusplus
}
#endif
