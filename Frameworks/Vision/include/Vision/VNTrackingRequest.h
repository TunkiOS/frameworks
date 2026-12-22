#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>

@class VNDetectedObjectObservation;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) VNRequestTrackingLevel : NSUInteger;
typedef enum VNRequestTrackingLevel VNRequestTrackingLevel;

enum VNRequestTrackingLevel : NSUInteger {
    VNRequestTrackingLevelAccurate = 0,
    VNRequestTrackingLevelFast
};

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNTrackingRequest : VNImageBasedRequest
- (NSUInteger)supportedNumberOfTrackersAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
@property (readwrite, nonatomic, strong) VNDetectedObjectObservation * _Nonnull inputObservation;
@property (assign, readwrite, nonatomic) VNRequestTrackingLevel trackingLevel;
@property (getter=isLastFrame, assign, readwrite, nonatomic) BOOL lastFrame;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
