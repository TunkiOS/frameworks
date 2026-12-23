#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

@class AVAssetTrackGroupInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// Tracks of which one is played at a time.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVAssetTrackGroup : NSObject <NSCopying> {
@private
    AVAssetTrackGroupInternal *_assetTrackGroup;
}
/// The numbers of the tracks.
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull trackIDs;
@end

#ifdef __cplusplus
}
#endif
