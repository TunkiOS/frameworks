#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

@class AVPlayerImageProvider;
@class AVAssetTrack;
@class AVPlayerItemTrackInternal;
@class AVPlayerItemTrack;

#ifdef __cplusplus
extern "C" {
#endif

/// Both fields are joined.
extern NSString *const _Nonnull AVPlayerItemTrackVideoFieldModeDeinterlaceFields API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// A track as it is played.
__attribute__((swift_attr("@MainActor"))) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayerItemTrack : NSObject {
@private
    AVPlayerItemTrackInternal *_playerItemTrack;
}
/// The track, or nil if it is known only while it plays.
@property (readonly, nonatomic, nullable) AVAssetTrack *assetTrack;
/// Whether it is played.
@property (getter=isEnabled, assign, nonatomic) BOOL enabled;
/// How many pictures a second it shows now.
@property (readonly) float currentVideoFrameRate API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How pictures of two fields are shown. Kept, but not used here.
@property (copy, nonatomic, nullable) NSString *videoFieldMode API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
