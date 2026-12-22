#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface VNDetectAnimalBodyPoseRequest : VNImageBasedRequest
- (nullable NSArray<VNAnimalBodyPoseObservationJointName> *)supportedJointNamesAndReturnError:(NSError * _Nullable * _Nullable)error;
- (nullable NSArray<VNAnimalBodyPoseObservationJointsGroupName> *)supportedJointsGroupNamesAndReturnError:(NSError * _Nullable * _Nullable)error;
@property (readonly, copy, nullable) NSArray<VNAnimalBodyPoseObservation *> *results;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) static const NSUInteger VNDetectAnimalBodyPoseRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
