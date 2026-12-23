#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVAssetTrackSegment.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTimeRange.h>

@class AVCompositionTrackSegmentInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// A part of such a track.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVCompositionTrackSegment : AVAssetTrackSegment {
@private
    AVCompositionTrackSegmentInternal *_priv;
}
/// One from a track of a file, and where it goes.
+ (nonnull instancetype)compositionTrackSegmentWithURL:(nonnull NSURL *)URL trackID:(CMPersistentTrackID)trackID sourceTimeRange:(CMTimeRange)sourceTimeRange targetTimeRange:(CMTimeRange)targetTimeRange;
/// One with nothing in it.
+ (nonnull instancetype)compositionTrackSegmentWithTimeRange:(CMTimeRange)timeRange;
/// Makes one from a track of a file, and where it goes.
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL trackID:(CMPersistentTrackID)trackID sourceTimeRange:(CMTimeRange)sourceTimeRange targetTimeRange:(CMTimeRange)targetTimeRange __attribute__((objc_designated_initializer));
/// Makes one with nothing in it.
- (nonnull instancetype)initWithTimeRange:(CMTimeRange)timeRange __attribute__((objc_designated_initializer));
/// Whether there is nothing in it.
@property (readonly, getter=isEmpty, nonatomic) BOOL empty;
/// The file it comes from, or nil.
@property (readonly, nonatomic, nullable) NSURL *sourceURL;
/// The number of the track in that file.
@property (readonly, nonatomic) CMPersistentTrackID sourceTrackID;
@end

#ifdef __cplusplus
}
#endif
