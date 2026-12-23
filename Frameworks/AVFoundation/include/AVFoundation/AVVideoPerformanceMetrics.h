#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

@class AVVideoPerformanceMetricsInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// How many pictures were shown, and how many weren't.
API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos)
@interface AVVideoPerformanceMetrics : NSObject {
@private
    AVVideoPerformanceMetricsInternal *_performanceMetricsInternal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// How many pictures there were.
@property (readonly, nonatomic) NSInteger totalNumberOfFrames;
/// How many came too late.
@property (readonly, nonatomic) NSInteger numberOfDroppedFrames;
/// How many were damaged. Always 0 here.
@property (readonly, nonatomic) NSInteger numberOfCorruptedFrames;
/// How many were shown in a way that saves power. Always 0 here.
@property (readonly, nonatomic) NSInteger numberOfFramesDisplayedUsingOptimizedCompositing;
/// How many seconds all pictures were late. Always 0 here.
@property (readonly, nonatomic) NSTimeInterval totalAccumulatedFrameDelay;
/// An older name for one of the counts above.
@property (readonly, nonatomic) unsigned long totalNumberOfVideoFrames API_UNAVAILABLE(ios, macos, tvos, watchos, visionos);
/// An older name for one of the counts above.
@property (readonly, nonatomic) unsigned long numberOfDroppedVideoFrames API_UNAVAILABLE(ios, macos, tvos, watchos, visionos);
/// An older name for one of the counts above.
@property (readonly, nonatomic) unsigned long numberOfCorruptedVideoFrames API_UNAVAILABLE(ios, macos, tvos, watchos, visionos);
/// An older name for one of the counts above.
@property (readonly, nonatomic) unsigned long numberOfDisplayCompositedVideoFrames API_UNAVAILABLE(ios, macos, tvos, watchos, visionos);
/// An older name for one of the counts above.
@property (readonly, nonatomic) unsigned long numberOfNonDisplayCompositedVideoFrames API_UNAVAILABLE(ios, macos, tvos, watchos, visionos);
/// An older name for the sum of the delays.
@property (readonly, nonatomic) double totalFrameDelay API_UNAVAILABLE(ios, macos, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
