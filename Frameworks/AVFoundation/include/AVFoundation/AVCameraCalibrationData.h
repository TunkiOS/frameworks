#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <simd/matrix_types.h>
#import <CoreGraphics/CGGeometry.h>

@class AVCameraCalibrationDataInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(14.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCameraCalibrationData : NSObject {
@private
    AVCameraCalibrationDataInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) matrix_float3x3 intrinsicMatrix;
@property (readonly, nonatomic) CGSize intrinsicMatrixReferenceDimensions;
@property (readonly, nonatomic) matrix_float4x3 extrinsicMatrix;
@property (readonly, nonatomic) float pixelSize;
@property (readonly, nonatomic, nullable) NSData *lensDistortionLookupTable;
@property (readonly, nonatomic, nullable) NSData *inverseLensDistortionLookupTable;
@property (readonly, nonatomic) CGPoint lensDistortionCenter;
@end

#ifdef __cplusplus
}
#endif
