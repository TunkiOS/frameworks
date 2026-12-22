#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>
#import <Vision/VNDetectHumanHandPoseRequest.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyNose API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyLeftEye API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyRightEye API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyLeftEar API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyRightEar API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyLeftShoulder API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyRightShoulder API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyNeck API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyLeftElbow API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyRightElbow API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyLeftWrist API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyRightWrist API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyLeftHip API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyRightHip API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyRoot API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyLeftKnee API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyRightKnee API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyLeftAnkle API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointKey _Nonnull VNBodyLandmarkKeyRightAnkle API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointGroupKey _Nonnull VNBodyLandmarkRegionKeyFace API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointGroupKey _Nonnull VNBodyLandmarkRegionKeyTorso API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointGroupKey _Nonnull VNBodyLandmarkRegionKeyLeftArm API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointGroupKey _Nonnull VNBodyLandmarkRegionKeyRightArm API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointGroupKey _Nonnull VNBodyLandmarkRegionKeyLeftLeg API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNRecognizedPointGroupKey _Nonnull VNBodyLandmarkRegionKeyRightLeg API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
typedef VNRecognizedPointKey VNHumanBodyPoseObservationJointName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("VNHumanBodyPoseObservation.JointName"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameNose API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameLeftEye API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameRightEye API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameLeftEar API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameRightEar API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameLeftShoulder API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameRightShoulder API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameNeck API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameLeftElbow API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameRightElbow API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameLeftWrist API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameRightWrist API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameLeftHip API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameRightHip API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameRoot API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameLeftKnee API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameRightKnee API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameLeftAnkle API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointName _Nonnull VNHumanBodyPoseObservationJointNameRightAnkle API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
typedef VNRecognizedPointGroupKey VNHumanBodyPoseObservationJointsGroupName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("VNHumanBodyPoseObservation.JointsGroupName"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointsGroupName _Nonnull VNHumanBodyPoseObservationJointsGroupNameFace API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointsGroupName _Nonnull VNHumanBodyPoseObservationJointsGroupNameTorso API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointsGroupName _Nonnull VNHumanBodyPoseObservationJointsGroupNameLeftArm API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointsGroupName _Nonnull VNHumanBodyPoseObservationJointsGroupNameRightArm API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointsGroupName _Nonnull VNHumanBodyPoseObservationJointsGroupNameLeftLeg API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointsGroupName _Nonnull VNHumanBodyPoseObservationJointsGroupNameRightLeg API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPoseObservationJointsGroupName _Nonnull VNHumanBodyPoseObservationJointsGroupNameAll API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNHumanBodyPoseObservation : VNRecognizedPointsObservation
@property (readonly, copy) NSArray<VNHumanBodyPoseObservationJointName> * _Nonnull availableJointNames;
@property (readonly, copy) NSArray<VNHumanBodyPoseObservationJointsGroupName> * _Nonnull availableJointsGroupNames;
- (nullable VNRecognizedPoint *)recognizedPointForJointName:(nonnull VNHumanBodyPoseObservationJointName)jointName error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("recognizedPoint(_:)")));
- (nullable NSDictionary<VNHumanBodyPoseObservationJointName,VNRecognizedPoint *> *)recognizedPointsForJointsGroupName:(nonnull VNHumanBodyPoseObservationJointsGroupName)jointsGroupName error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("recognizedPoints(_:)")));
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNDetectHumanBodyPoseRequest : VNImageBasedRequest
+ (nullable NSArray<VNHumanBodyPoseObservationJointName> *)supportedJointNamesForRevision:(NSUInteger)revision error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(11.0, 14.0), ios(14.0, 17.0), tvos(14.0, 17.0));
- (nullable NSArray<VNHumanBodyPoseObservationJointName> *)supportedJointNamesAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
+ (nullable NSArray<VNHumanBodyPoseObservationJointsGroupName> *)supportedJointsGroupNamesForRevision:(NSUInteger)revision error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(11.0, 14.0), ios(14.0, 17.0), tvos(14.0, 17.0));
- (nullable NSArray<VNHumanBodyPoseObservationJointsGroupName> *)supportedJointsGroupNamesAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
@property (readonly, copy, nullable) NSArray<VNHumanBodyPoseObservation *> *results;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) static const NSUInteger VNDetectHumanBodyPoseRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
