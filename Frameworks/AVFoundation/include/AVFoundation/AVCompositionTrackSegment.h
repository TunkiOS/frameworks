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

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVCompositionTrackSegment : AVAssetTrackSegment {
@private
    AVCompositionTrackSegmentInternal *_priv;
}
+ (nonnull instancetype)compositionTrackSegmentWithURL:(nonnull NSURL *)URL trackID:(CMPersistentTrackID)trackID sourceTimeRange:(CMTimeRange)sourceTimeRange targetTimeRange:(CMTimeRange)targetTimeRange;
+ (nonnull instancetype)compositionTrackSegmentWithTimeRange:(CMTimeRange)timeRange;
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL trackID:(CMPersistentTrackID)trackID sourceTimeRange:(CMTimeRange)sourceTimeRange targetTimeRange:(CMTimeRange)targetTimeRange __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithTimeRange:(CMTimeRange)timeRange __attribute__((objc_designated_initializer));
@property (readonly, getter=isEmpty, nonatomic) BOOL empty;
@property (readonly, nonatomic, nullable) NSURL *sourceURL;
@property (readonly, nonatomic) CMPersistentTrackID sourceTrackID;
@end

#ifdef __cplusplus
}
#endif
