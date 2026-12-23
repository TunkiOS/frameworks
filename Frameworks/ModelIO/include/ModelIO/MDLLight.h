#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ModelIO/ModelIOExports.h>
#import <ModelIO/MDLTransform.h>
#import <CoreGraphics/CoreGraphics.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MDLLightType : NSUInteger;
typedef enum MDLLightType MDLLightType;

/// What a light is like.
enum MDLLightType : NSUInteger {
    /// It isn't known.
    MDLLightTypeUnknown = 0,
    /// It is everywhere.
    MDLLightTypeAmbient,
    /// It comes from one side, like the sun.
    MDLLightTypeDirectional,
    /// It is a cone.
    MDLLightTypeSpot,
    /// It goes from a point to all sides.
    MDLLightTypePoint,
    /// It comes from a line.
    MDLLightTypeLinear,
    /// It comes from a disc.
    MDLLightTypeDiscArea,
    /// It comes from a rectangle.
    MDLLightTypeRectangularArea,
    /// It comes from something between a disc and a rectangle.
    MDLLightTypeSuperElliptical,
    /// It was measured.
    MDLLightTypePhotometric,
    /// It was collected at a place.
    MDLLightTypeProbe,
    /// It comes from an image all around.
    MDLLightTypeEnvironment
};
@class MDLColorSpec;
@class MDLTexture;

/// A light.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLLight : MDLObject
/// The light that comes to a place.
- (nonnull CGColorRef)irradianceAtPoint:(vector_float3)point;
/// The light that comes to a place, in a color space.
- (nonnull CGColorRef)irradianceAtPoint:(vector_float3)point colorSpace:(nonnull CGColorSpaceRef)colorSpace;
/// What it is like.
@property (readwrite, nonatomic) MDLLightType lightType;
/// The name of its color space.
@property (readwrite, copy, nonatomic) NSString * _Nonnull colorSpace;
@end

/// A light as real lamps are.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLPhysicallyPlausibleLight : MDLLight
/// Sets the color to that of something as hot as this, in kelvins.
- (void)setColorByTemperature:(float)temperature;
/// Its color.
@property (nonatomic, nullable) CGColorRef color;
/// How bright it is.
@property (readwrite, nonatomic) float lumens;
/// How wide the bright part of the cone is, in degrees.
@property (readwrite, nonatomic) float innerConeAngle;
/// How wide the whole cone is, in degrees.
@property (readwrite, nonatomic) float outerConeAngle;
/// How far away it starts to get weaker.
@property (readwrite, nonatomic) float attenuationStartDistance;
/// How far away there is nothing left.
@property (readwrite, nonatomic) float attenuationEndDistance;
@end

/// A light that comes from an area.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLAreaLight : MDLPhysicallyPlausibleLight
/// How large the area is.
@property (readwrite, nonatomic) float areaRadius;
/// How much it is like a rectangle.
@property (readwrite, nonatomic) vector_float2 superEllipticPower;
/// How many times wider than high it is.
@property (readwrite, nonatomic) float aspect;
@end

/// A light that was measured.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLPhotometricLight : MDLPhysicallyPlausibleLight
/// Reads the values from an IES file.
- (nullable instancetype)initWithIESProfile:(nonnull NSURL *)URL;
/// Describes the light by spherical harmonics of some levels.
- (void)generateSphericalHarmonicsFromLight:(NSUInteger)sphericalHarmonicsLevel;
/// Makes the image of the light on a cube.
- (void)generateCubemapFromLight:(NSUInteger)textureSize;
/// Makes an image of the light, and returns it.
- (nonnull MDLTexture *)generateTexture:(NSUInteger)textureSize API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// The image of the light on a cube.
@property (readonly, retain, nonatomic, nullable) MDLTexture *lightCubeMap;
/// How many levels of spherical harmonics describe the light.
@property (readonly, nonatomic) NSUInteger sphericalHarmonicsLevel;
/// The spherical harmonics that describe the light.
@property (readonly, copy, nonatomic, nullable) NSData *sphericalHarmonicsCoefficients;
@end

/// The light that was collected at a place.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLLightProbe : MDLLight
/// Makes one of two images on cubes.
- (nonnull instancetype)initWithReflectiveTexture:(nullable MDLTexture *)reflectiveTexture irradianceTexture:(nullable MDLTexture *)irradianceTexture;
/// Describes the light by spherical harmonics of some levels.
- (void)generateSphericalHarmonicsFromIrradiance:(NSUInteger)sphericalHarmonicsLevel;
/// What a mirror at the place shows.
@property (readonly, retain, nonatomic, nullable) MDLTexture *reflectiveTexture;
/// What something white at the place looks like.
@property (readonly, retain, nonatomic, nullable) MDLTexture *irradianceTexture;
/// How many levels of spherical harmonics describe the light.
@property (readonly, nonatomic) NSUInteger sphericalHarmonicsLevel;
/// The spherical harmonics that describe the light.
@property (readonly, copy, nonatomic, nullable) NSData *sphericalHarmonicsCoefficients;
@end

/// Probes that are worked out.
@interface MDLLightProbe(MDLLightBaking)
/// Collects the light of some lights and objects at a place.
+ (nullable MDLLightProbe *)lightProbeWithTextureSize:(NSInteger)textureSize forLocation:(nonnull MDLTransform *)transform lightsToConsider:(nonnull NSArray<MDLLight *> *)lightsToConsider objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider reflectiveCubemap:(nullable MDLTexture *)reflectiveCubemap irradianceCubemap:(nullable MDLTexture *)irradianceCubemap;
@end

#ifdef __cplusplus
}
#endif
