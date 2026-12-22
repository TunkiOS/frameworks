#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaption.h>
#import <AVFoundation/AVCaptionGroup.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVCaptionGrouper : NSObject {
@private
    NSMutableArray<AVCaption *> *_captionCollector;
    CMTime _captionGroupStartTime;
}
- (void)addCaption:(nonnull AVCaption *)input;
- (nonnull NSArray<AVCaptionGroup *> *)flushAddedCaptionsIntoGroupsUpToTime:(CMTime)upToTime;
@end

#ifdef __cplusplus
}
#endif
