#pragma once
#include <os/availability.h>
#import <Vision/VNStatefulRequest.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) VNTrackOpticalFlowRequestComputationAccuracy : NSUInteger;
typedef enum VNTrackOpticalFlowRequestComputationAccuracy VNTrackOpticalFlowRequestComputationAccuracy API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));

enum __attribute__((swift_name("VNTrackOpticalFlowRequest.ComputationAccuracy"))) VNTrackOpticalFlowRequestComputationAccuracy : NSUInteger {
    VNTrackOpticalFlowRequestComputationAccuracyLow = 0,
    VNTrackOpticalFlowRequestComputationAccuracyMedium,
    VNTrackOpticalFlowRequestComputationAccuracyHigh,
    VNTrackOpticalFlowRequestComputationAccuracyVeryHigh
};

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface VNTrackOpticalFlowRequest : VNStatefulRequest
- (nonnull instancetype)init;
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler;
@property (assign, readwrite, nonatomic) VNTrackOpticalFlowRequestComputationAccuracy computationAccuracy;
@property (assign, readwrite, nonatomic) OSType outputPixelFormat;
@property (assign, readwrite, nonatomic) BOOL keepNetworkOutput;
@property (readonly, copy, nullable) NSArray<VNPixelBufferObservation *> *results;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) static const NSUInteger VNTrackOpticalFlowRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
