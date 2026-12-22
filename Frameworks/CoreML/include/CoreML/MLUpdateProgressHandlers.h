#pragma once
#include <os/availability.h>
#import <CoreML/CoreML.h>

@class MLUpdateContext;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(14.0))
@interface MLUpdateProgressHandlers : NSObject
- (nonnull instancetype)initForEvents:(MLUpdateProgressEvent)interestedEvents progressHandler:(nullable void (^)(MLUpdateContext * _Nonnull))progressHandler completionHandler:(nonnull void (^)(MLUpdateContext * _Nonnull))completionHandler;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull id)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
