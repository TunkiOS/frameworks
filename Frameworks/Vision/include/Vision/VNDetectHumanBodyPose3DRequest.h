#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>
#import <Vision/VNTypes.h>
#import <Vision/VNStatefulRequest.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface VNDetectHumanBodyPose3DRequest : VNStatefulRequest
- (nonnull instancetype)init;
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler;
- (nullable NSArray<VNHumanBodyPose3DObservationJointName> *)supportedJointNamesAndReturnError:(NSError * _Nullable * _Nullable)error;
- (nullable NSArray<VNHumanBodyPose3DObservationJointsGroupName> *)supportedJointsGroupNamesAndReturnError:(NSError * _Nullable * _Nullable)error;
@property (readonly, copy, nullable) NSArray<VNHumanBodyPose3DObservation *> *results;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) static const NSUInteger VNDetectHumanBodyPose3DRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
