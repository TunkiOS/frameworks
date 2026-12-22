#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>

typedef VNRecognizedPointKey VNHumanHandPoseObservationJointName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("VNHumanHandPoseObservation.JointName"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameWrist API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameThumbCMC API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameThumbMP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameThumbIP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameThumbTip API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameIndexMCP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameIndexPIP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameIndexDIP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameIndexTip API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameMiddleMCP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameMiddlePIP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameMiddleDIP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameMiddleTip API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameRingMCP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameRingPIP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameRingDIP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameRingTip API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameLittleMCP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameLittlePIP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameLittleDIP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointName _Nonnull VNHumanHandPoseObservationJointNameLittleTip API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
typedef VNRecognizedPointGroupKey VNHumanHandPoseObservationJointsGroupName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("VNHumanHandPoseObservation.JointsGroupName"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointsGroupName _Nonnull VNHumanHandPoseObservationJointsGroupNameThumb API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointsGroupName _Nonnull VNHumanHandPoseObservationJointsGroupNameIndexFinger API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointsGroupName _Nonnull VNHumanHandPoseObservationJointsGroupNameMiddleFinger API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointsGroupName _Nonnull VNHumanHandPoseObservationJointsGroupNameRingFinger API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointsGroupName _Nonnull VNHumanHandPoseObservationJointsGroupNameLittleFinger API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern const VNHumanHandPoseObservationJointsGroupName _Nonnull VNHumanHandPoseObservationJointsGroupNameAll API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNHumanHandPoseObservation : VNRecognizedPointsObservation
@property (readonly, copy) NSArray<VNHumanHandPoseObservationJointName> * _Nonnull availableJointNames;
@property (readonly, copy) NSArray<VNHumanHandPoseObservationJointsGroupName> * _Nonnull availableJointsGroupNames;
- (nullable VNRecognizedPoint *)recognizedPointForJointName:(nonnull VNHumanHandPoseObservationJointName)jointName error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("recognizedPoint(_:)")));
- (nullable NSDictionary<VNHumanHandPoseObservationJointName,VNRecognizedPoint *> *)recognizedPointsForJointsGroupName:(nonnull VNHumanHandPoseObservationJointsGroupName)jointsGroupName error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("recognizedPoints(_:)")));
@property (readonly) VNChirality chirality API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNDetectHumanHandPoseRequest : VNImageBasedRequest
+ (nullable NSArray<VNHumanHandPoseObservationJointName> *)supportedJointNamesForRevision:(NSUInteger)revision error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(11.0, 14.0), ios(14.0, 17.0), tvos(14.0, 17.0));
- (nullable NSArray<VNHumanHandPoseObservationJointName> *)supportedJointNamesAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
+ (nullable NSArray<VNHumanHandPoseObservationJointsGroupName> *)supportedJointsGroupNamesForRevision:(NSUInteger)revision error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(11.0, 14.0), ios(14.0, 17.0), tvos(14.0, 17.0));
- (nullable NSArray<VNHumanHandPoseObservationJointsGroupName> *)supportedJointsGroupNamesAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
@property (assign, readwrite) NSUInteger maximumHandCount;
@property (readonly, copy, nullable) NSArray<VNHumanHandPoseObservation *> *results;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) static const NSUInteger VNDetectHumanHandPoseRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
