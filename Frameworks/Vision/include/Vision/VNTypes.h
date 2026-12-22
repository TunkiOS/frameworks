#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Vision/VNDefines.h>

typedef float VNConfidence;
typedef float VNAspectRatio;
typedef float VNDegrees;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) VNImageCropAndScaleOption : NSUInteger;
typedef enum VNImageCropAndScaleOption VNImageCropAndScaleOption;

enum VNImageCropAndScaleOption : NSUInteger {
    VNImageCropAndScaleOptionCenterCrop = 0,
    VNImageCropAndScaleOptionScaleFit = 1,
    VNImageCropAndScaleOptionScaleFill = 2,
    VNImageCropAndScaleOptionScaleFitRotate90CCW = 256 + VNImageCropAndScaleOptionScaleFit,
    VNImageCropAndScaleOptionScaleFillRotate90CCW = 256 + VNImageCropAndScaleOptionScaleFill
};
typedef NSString *VNComputeStage API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const VNComputeStage VNComputeStageMain __attribute__((swift_name("main"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNComputeStage VNComputeStagePostProcessing __attribute__((swift_name("postProcessing"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
typedef NSString *VNBarcodeSymbology __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyAztec __attribute__((swift_name("aztec"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyCode39 __attribute__((swift_name("code39"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyCode39Checksum __attribute__((swift_name("code39Checksum"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyCode39FullASCII __attribute__((swift_name("code39FullASCII"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyCode39FullASCIIChecksum __attribute__((swift_name("code39FullASCIIChecksum"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyCode93 __attribute__((swift_name("code93"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyCode93i __attribute__((swift_name("code93i"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyCode128 __attribute__((swift_name("code128"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyDataMatrix __attribute__((swift_name("dataMatrix"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyEAN8 __attribute__((swift_name("ean8"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyEAN13 __attribute__((swift_name("ean13"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyI2of5 __attribute__((swift_name("i2of5"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyI2of5Checksum __attribute__((swift_name("i2of5Checksum"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyITF14 __attribute__((swift_name("itf14"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyPDF417 __attribute__((swift_name("pdf417"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyQR __attribute__((swift_name("qr"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyUPCE __attribute__((swift_name("upce"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyCodabar __attribute__((swift_name("codabar"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyGS1DataBar __attribute__((swift_name("gs1DataBar"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyGS1DataBarExpanded __attribute__((swift_name("gs1DataBarExpanded"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyGS1DataBarLimited __attribute__((swift_name("gs1DataBarLimited"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyMicroPDF417 __attribute__((swift_name("microPDF417"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyMicroQR __attribute__((swift_name("microQR"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern const VNBarcodeSymbology VNBarcodeSymbologyMSIPlessey __attribute__((swift_name("msiPlessey"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
enum __attribute__((enum_extensibility(open))) VNElementType : NSUInteger;
typedef enum VNElementType VNElementType API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));

enum VNElementType : NSUInteger {
    VNElementTypeUnknown = 0,
    VNElementTypeFloat = 1,
    VNElementTypeDouble = 2
};
typedef NSString *VNVideoProcessingOption __attribute__((swift_wrapper(enum))) API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNVideoProcessingOption VNVideoProcessingOptionFrameCadence API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
__attribute__((visibility("default"))) extern const VNVideoProcessingOption VNVideoProcessingOptionTimeInterval API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
enum __attribute__((enum_extensibility(closed))) VNChirality : NSInteger;
typedef enum VNChirality VNChirality API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));

enum VNChirality : NSInteger {
    VNChiralityUnknown = 0,
    VNChiralityLeft = -1,
    VNChiralityRight = 1
};
enum __attribute__((enum_extensibility(closed))) VNPointsClassification : NSInteger;
typedef enum VNPointsClassification VNPointsClassification API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));

enum VNPointsClassification : NSInteger {
    VNPointsClassificationDisconnected = 0,
    VNPointsClassificationOpenPath,
    VNPointsClassificationClosedPath
};
enum __attribute__((enum_extensibility(closed))) VNBarcodeCompositeType : NSInteger;
typedef enum VNBarcodeCompositeType VNBarcodeCompositeType API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));

enum VNBarcodeCompositeType : NSInteger {
    VNBarcodeCompositeTypeNone = 0,
    VNBarcodeCompositeTypeLinked,
    VNBarcodeCompositeTypeGS1TypeA,
    VNBarcodeCompositeTypeGS1TypeB,
    VNBarcodeCompositeTypeGS1TypeC
};
typedef NSString *VNRecognizedPointKey __attribute__((swift_wrapper(enum)));
typedef NSString *VNRecognizedPointGroupKey __attribute__((swift_wrapper(enum)));
typedef VNRecognizedPointKey VNAnimalBodyPoseObservationJointName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("VNAnimalBodyPoseObservation.JointName"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameLeftEarTop API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameRightEarTop API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameLeftEarMiddle API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameRightEarMiddle API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameLeftEarBottom API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameRightEarBottom API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameLeftEye API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameRightEye API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameNose API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameNeck API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameLeftFrontElbow API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameRightFrontElbow API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameLeftFrontKnee API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameRightFrontKnee API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameLeftFrontPaw API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameRightFrontPaw API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameLeftBackElbow API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameRightBackElbow API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameLeftBackKnee API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameRightBackKnee API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameLeftBackPaw API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameRightBackPaw API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameTailTop API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameTailMiddle API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointName VNAnimalBodyPoseObservationJointNameTailBottom API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
typedef VNRecognizedPointGroupKey VNAnimalBodyPoseObservationJointsGroupName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("VNAnimalBodyPoseObservation.JointsGroupName"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointsGroupName VNAnimalBodyPoseObservationJointsGroupNameHead API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointsGroupName VNAnimalBodyPoseObservationJointsGroupNameTrunk API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointsGroupName VNAnimalBodyPoseObservationJointsGroupNameForelegs API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointsGroupName VNAnimalBodyPoseObservationJointsGroupNameHindlegs API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointsGroupName VNAnimalBodyPoseObservationJointsGroupNameTail API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNAnimalBodyPoseObservationJointsGroupName VNAnimalBodyPoseObservationJointsGroupNameAll API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
typedef VNRecognizedPointKey VNHumanBodyPose3DObservationJointName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("VNHumanBodyPose3DObservation.JointName"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameRoot API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameRightHip API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameRightKnee API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameRightAnkle API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameLeftHip API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameLeftKnee API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameLeftAnkle API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameSpine API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameCenterShoulder API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameCenterHead API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameTopHead API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameLeftShoulder API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameLeftElbow API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameLeftWrist API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameRightShoulder API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameRightElbow API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointName VNHumanBodyPose3DObservationJointNameRightWrist API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
typedef VNRecognizedPointGroupKey VNHumanBodyPose3DObservationJointsGroupName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("VNHumanBodyPose3DObservation.JointsGroupName"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointsGroupName VNHumanBodyPose3DObservationJointsGroupNameHead API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointsGroupName VNHumanBodyPose3DObservationJointsGroupNameTorso API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointsGroupName VNHumanBodyPose3DObservationJointsGroupNameLeftArm API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointsGroupName VNHumanBodyPose3DObservationJointsGroupNameRightArm API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointsGroupName VNHumanBodyPose3DObservationJointsGroupNameLeftLeg API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointsGroupName VNHumanBodyPose3DObservationJointsGroupNameRightLeg API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern const VNHumanBodyPose3DObservationJointsGroupName VNHumanBodyPose3DObservationJointsGroupNameAll API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));

#ifdef __cplusplus
}
#endif
