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

/// How a camera sees.
enum MDLCameraProjection : NSUInteger {
    /// What is far away is smaller.
    MDLCameraProjectionPerspective = 0,
    /// Everything has its own size.
    MDLCameraProjectionOrthographic = 1
};

/// Something that looks at objects.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLCamera : MDLObject
/// What turns places before the camera into places in the image.
@property (readonly, nonatomic) matrix_float4x4 projectionMatrix;
/// How it sees.
@property (assign, nonatomic) MDLCameraProjection projection;
/// Moves back until all of a box can be seen.
- (void)frameBoundingBox:(MDLAxisAlignedBoundingBox)boundingBox setNearAndFar:(BOOL)setNearAndFar;
/// Turns to a place.
- (void)lookAt:(vector_float3)focusPosition;
/// Goes to a place and turns to another.
- (void)lookAt:(vector_float3)focusPosition from:(vector_float3)cameraPosition;
/// Which way a pixel is.
- (vector_float3)rayTo:(vector_int2)pixel forViewPort:(vector_int2)size;
/// The nearest that can be seen.
@property (assign, nonatomic) float nearVisibilityDistance;
/// The farthest that can be seen.
@property (assign, nonatomic) float farVisibilityDistance;
/// How many meters one unit is.
@property (assign, nonatomic) float worldToMetersConversionScale;
/// How much straight lines are bent.
@property (assign, nonatomic) float barrelDistortion;
/// How much straight lines are bent, for lenses that see very much.
@property (assign, nonatomic) float fisheyeDistortion;
/// How much darker the corners are.
@property (assign, nonatomic) float opticalVignetting;
/// How far colors come apart.
@property (assign, nonatomic) float chromaticAberration;
/// The focal length of the lens, in millimeters.
@property (assign, nonatomic) float focalLength;
/// How far away things are sharp.
@property (assign, nonatomic) float focusDistance;
/// How much it sees, in degrees.
@property (assign, nonatomic) float fieldOfView;
/// How far the aperture is closed.
@property (assign, nonatomic) float fStop;
/// How many blades the aperture has.
@property (assign, nonatomic) NSUInteger apertureBladeCount;
/// How large a point becomes at most when it isn't sharp.
@property (assign, nonatomic) float maximumCircleOfConfusion;
/// What a point looks like when it isn't sharp, as an image.
- (nonnull MDLTexture *)bokehKernelWithSize:(vector_int2)size;
/// How many seconds the shutter is open.
@property (assign, nonatomic) NSTimeInterval shutterOpenInterval;
/// How high the sensor is, in millimeters.
@property (assign, nonatomic) float sensorVerticalAperture;
/// How many times wider than high the sensor is.
@property (assign, nonatomic) float sensorAspect;
/// How much larger the sensor is made.
@property (assign, nonatomic) vector_float2 sensorEnlargement;
/// How far the sensor is moved.
@property (assign, nonatomic) vector_float2 sensorShift;
/// How much light is added.
@property (assign, nonatomic) vector_float3 flash;
/// Where dark and bright parts are pressed together.
@property (assign, nonatomic) vector_float2 exposureCompression;
/// How much light of each color is taken.
@property (assign, nonatomic) vector_float3 exposure;
@end

/// Two cameras side by side, as eyes are.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLStereoscopicCamera : MDLCamera
/// How far they are apart, in millimeters.
@property (assign, nonatomic) float interPupillaryDistance;
/// How far the left one is turned in, in degrees.
@property (assign, nonatomic) float leftVergence;
/// How far the right one is turned in, in degrees.
@property (assign, nonatomic) float rightVergence;
/// How much both see the same.
@property (assign, nonatomic) float overlap;
/// What turns places into places before the left one.
@property (readonly, nonatomic) matrix_float4x4 leftViewMatrix;
/// What turns places into places before the right one.
@property (readonly, nonatomic) matrix_float4x4 rightViewMatrix;
/// What turns places before the left one into places in its image.
@property (readonly, nonatomic) matrix_float4x4 leftProjectionMatrix;
/// What turns places before the right one into places in its image.
@property (readonly, nonatomic) matrix_float4x4 rightProjectionMatrix;
@end

#ifdef __cplusplus
}
#endif
