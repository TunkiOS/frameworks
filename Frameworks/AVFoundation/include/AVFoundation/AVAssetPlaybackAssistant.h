#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

@class AVAsset;
typedef NSString *AVAssetPlaybackConfigurationOption __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));

#ifdef __cplusplus
extern "C" {
#endif

extern const AVAssetPlaybackConfigurationOption _Nonnull AVAssetPlaybackConfigurationOptionStereoVideo API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
extern const AVAssetPlaybackConfigurationOption _Nonnull AVAssetPlaybackConfigurationOptionStereoMultiviewVideo API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
extern const AVAssetPlaybackConfigurationOption _Nonnull AVAssetPlaybackConfigurationOptionSpatialVideo API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
extern const AVAssetPlaybackConfigurationOption _Nonnull AVAssetPlaybackConfigurationOptionNonRectilinearProjection API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
extern const AVAssetPlaybackConfigurationOption _Nonnull AVAssetPlaybackConfigurationOptionAppleImmersiveVideo API_AVAILABLE(macos(26.0), visionos(26.0)) API_UNAVAILABLE(ios, tvos, watchos);

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0))
@interface AVAssetPlaybackAssistant : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetPlaybackAssistantWithAsset:(nonnull AVAsset *)asset;
- (void)loadPlaybackConfigurationOptionsWithCompletionHandler:(nonnull void (^)(NSArray<AVAssetPlaybackConfigurationOption> * _Nonnull))completionHandler __attribute__((swift_async_name("getter:playbackConfigurationOptions()")));
@end

#ifdef __cplusplus
}
#endif
