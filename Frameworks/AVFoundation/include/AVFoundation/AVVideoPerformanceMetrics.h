#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

@class AVVideoPerformanceMetricsInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos)
@interface AVVideoPerformanceMetrics : NSObject {
@private
    AVVideoPerformanceMetricsInternal *_performanceMetricsInternal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSInteger totalNumberOfFrames;
@property (readonly, nonatomic) NSInteger numberOfDroppedFrames;
@property (readonly, nonatomic) NSInteger numberOfCorruptedFrames;
@property (readonly, nonatomic) NSInteger numberOfFramesDisplayedUsingOptimizedCompositing;
@property (readonly, nonatomic) NSTimeInterval totalAccumulatedFrameDelay;
@property (readonly, nonatomic) unsigned long totalNumberOfVideoFrames API_UNAVAILABLE(ios, macos, tvos, watchos, visionos);
@property (readonly, nonatomic) unsigned long numberOfDroppedVideoFrames API_UNAVAILABLE(ios, macos, tvos, watchos, visionos);
@property (readonly, nonatomic) unsigned long numberOfCorruptedVideoFrames API_UNAVAILABLE(ios, macos, tvos, watchos, visionos);
@property (readonly, nonatomic) unsigned long numberOfDisplayCompositedVideoFrames API_UNAVAILABLE(ios, macos, tvos, watchos, visionos);
@property (readonly, nonatomic) unsigned long numberOfNonDisplayCompositedVideoFrames API_UNAVAILABLE(ios, macos, tvos, watchos, visionos);
@property (readonly, nonatomic) double totalFrameDelay API_UNAVAILABLE(ios, macos, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
