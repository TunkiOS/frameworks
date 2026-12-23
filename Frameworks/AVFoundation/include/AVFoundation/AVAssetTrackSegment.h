#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTimeRange.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A part of a track.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVAssetTrackSegment : NSObject {
@private
    CMTimeMapping _timeMapping;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The time of the media, and the time of the track it is played at.
@property (readonly, nonatomic) CMTimeMapping timeMapping;
/// Whether nothing is played there.
@property (readonly, getter=isEmpty, nonatomic) BOOL empty;
@end

#ifdef __cplusplus
}
#endif
