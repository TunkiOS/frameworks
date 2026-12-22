#pragma once
#include <os/availability.h>
#import <Vision/VNTargetedImageRequest.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) VNGenerateOpticalFlowRequestComputationAccuracy : NSUInteger;
typedef enum VNGenerateOpticalFlowRequestComputationAccuracy VNGenerateOpticalFlowRequestComputationAccuracy API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

enum __attribute__((swift_name("VNGenerateOpticalFlowRequest.ComputationAccuracy"))) VNGenerateOpticalFlowRequestComputationAccuracy : NSUInteger {
    VNGenerateOpticalFlowRequestComputationAccuracyLow = 0,
    VNGenerateOpticalFlowRequestComputationAccuracyMedium,
    VNGenerateOpticalFlowRequestComputationAccuracyHigh,
    VNGenerateOpticalFlowRequestComputationAccuracyVeryHigh
};

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNGenerateOpticalFlowRequest : VNTargetedImageRequest
@property (assign, readwrite, nonatomic) VNGenerateOpticalFlowRequestComputationAccuracy computationAccuracy;
@property (assign, readwrite, nonatomic) OSType outputPixelFormat;
@property (assign, readwrite, nonatomic) BOOL keepNetworkOutput API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0));
@property (readonly, copy, nullable) NSArray<VNPixelBufferObservation *> *results;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) static const NSUInteger VNGenerateOpticalFlowRequestRevision1 = 1;
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) static const NSUInteger VNGenerateOpticalFlowRequestRevision2 = 2;

#ifdef __cplusplus
}
#endif
