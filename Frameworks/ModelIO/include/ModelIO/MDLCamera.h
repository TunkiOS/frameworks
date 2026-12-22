#pragma once
#include <os/availability.h>
#import <ModelIO/MDLTypes.h>
#import <ModelIO/MDLTransform.h>

@class MDLTexture;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MDLCameraProjection : NSUInteger;
typedef enum MDLCameraProjection MDLCameraProjection;

enum MDLCameraProjection : NSUInteger {
    MDLCameraProjectionPerspective = 0,
    MDLCameraProjectionOrthographic = 1
};

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLCamera : MDLObject
@property (readonly, nonatomic) matrix_float4x4 projectionMatrix;
@property (assign, nonatomic) MDLCameraProjection projection;
- (void)frameBoundingBox:(MDLAxisAlignedBoundingBox)boundingBox setNearAndFar:(BOOL)setNearAndFar;
- (void)lookAt:(vector_float3)focusPosition;
- (void)lookAt:(vector_float3)focusPosition from:(vector_float3)cameraPosition;
- (vector_float3)rayTo:(vector_int2)pixel forViewPort:(vector_int2)size;
@property (assign, nonatomic) float nearVisibilityDistance;
@property (assign, nonatomic) float farVisibilityDistance;
@property (assign, nonatomic) float worldToMetersConversionScale;
@property (assign, nonatomic) float barrelDistortion;
@property (assign, nonatomic) float fisheyeDistortion;
@property (assign, nonatomic) float opticalVignetting;
@property (assign, nonatomic) float chromaticAberration;
@property (assign, nonatomic) float focalLength;
@property (assign, nonatomic) float focusDistance;
@property (assign, nonatomic) float fieldOfView;
@property (assign, nonatomic) float fStop;
@property (assign, nonatomic) NSUInteger apertureBladeCount;
@property (assign, nonatomic) float maximumCircleOfConfusion;
- (nonnull MDLTexture *)bokehKernelWithSize:(vector_int2)size;
@property (assign, nonatomic) NSTimeInterval shutterOpenInterval;
@property (assign, nonatomic) float sensorVerticalAperture;
@property (assign, nonatomic) float sensorAspect;
@property (assign, nonatomic) vector_float2 sensorEnlargement;
@property (assign, nonatomic) vector_float2 sensorShift;
@property (assign, nonatomic) vector_float3 flash;
@property (assign, nonatomic) vector_float2 exposureCompression;
@property (assign, nonatomic) vector_float3 exposure;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLStereoscopicCamera : MDLCamera
@property (assign, nonatomic) float interPupillaryDistance;
@property (assign, nonatomic) float leftVergence;
@property (assign, nonatomic) float rightVergence;
@property (assign, nonatomic) float overlap;
@property (readonly, nonatomic) matrix_float4x4 leftViewMatrix;
@property (readonly, nonatomic) matrix_float4x4 rightViewMatrix;
@property (readonly, nonatomic) matrix_float4x4 leftProjectionMatrix;
@property (readonly, nonatomic) matrix_float4x4 rightProjectionMatrix;
@end

#ifdef __cplusplus
}
#endif
