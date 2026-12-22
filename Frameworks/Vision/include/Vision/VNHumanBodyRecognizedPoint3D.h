#pragma once
#include <os/availability.h>
#import <Vision/VNRecognizedPoint3D.h>
#import <Vision/VNTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface VNHumanBodyRecognizedPoint3D : VNRecognizedPoint3D
@property (readonly) simd_float4x4 localPosition;
@property (readonly) VNHumanBodyPose3DObservationJointName _Nonnull parentJoint;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
