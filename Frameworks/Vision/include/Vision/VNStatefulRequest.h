#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNRequestHandler.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNStatefulRequest : VNImageBasedRequest
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler __attribute__((unavailable));
- (nonnull instancetype)initWithFrameAnalysisSpacing:(CMTime)frameAnalysisSpacing completionHandler:(nullable VNRequestCompletionHandler)completionHandler;
@property (readonly) NSInteger minimumLatencyFrameCount;
@property (readonly) CMTime frameAnalysisSpacing;
@end

#ifdef __cplusplus
}
#endif
