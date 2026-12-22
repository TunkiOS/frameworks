#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTimeRange.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVAssetTrackSegment : NSObject {
@private
    CMTimeMapping _timeMapping;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) CMTimeMapping timeMapping;
@property (readonly, getter=isEmpty, nonatomic) BOOL empty;
@end

#ifdef __cplusplus
}
#endif
