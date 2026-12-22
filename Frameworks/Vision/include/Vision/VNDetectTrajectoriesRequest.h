#pragma once
#include <os/availability.h>
#import <Vision/VNStatefulRequest.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNDetectTrajectoriesRequest : VNStatefulRequest
- (nonnull instancetype)initWithFrameAnalysisSpacing:(CMTime)frameAnalysisSpacing completionHandler:(nullable VNRequestCompletionHandler)completionHandler __attribute__((unavailable));
- (nonnull instancetype)initWithFrameAnalysisSpacing:(CMTime)frameAnalysisSpacing trajectoryLength:(NSInteger)trajectoryLength completionHandler:(nullable VNRequestCompletionHandler)completionHandler;
@property (readonly) NSInteger trajectoryLength;
@property (assign, readwrite, nonatomic) float objectMinimumNormalizedRadius;
@property (assign, readwrite, nonatomic) float minimumObjectSize API_DEPRECATED("No longer supported.", ios(14.0, 14.0), macos(11.0, 11.0), tvos(14.0, 14.0));
@property (assign, readwrite, nonatomic) float objectMaximumNormalizedRadius;
@property (assign, readwrite, nonatomic) float maximumObjectSize API_DEPRECATED("No longer supported.", ios(14.0, 14.0), macos(11.0, 11.0), tvos(14.0, 14.0));
@property (assign, readwrite, nonatomic) CMTime targetFrameTime API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@property (readonly, copy, nullable) NSArray<VNTrajectoryObservation *> *results;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) static const NSUInteger VNDetectTrajectoriesRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
