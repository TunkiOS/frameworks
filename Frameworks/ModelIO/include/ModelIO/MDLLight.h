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

enum MDLLightType : NSUInteger {
    MDLLightTypeUnknown = 0,
    MDLLightTypeAmbient,
    MDLLightTypeDirectional,
    MDLLightTypeSpot,
    MDLLightTypePoint,
    MDLLightTypeLinear,
    MDLLightTypeDiscArea,
    MDLLightTypeRectangularArea,
    MDLLightTypeSuperElliptical,
    MDLLightTypePhotometric,
    MDLLightTypeProbe,
    MDLLightTypeEnvironment
};
@class MDLColorSpec;
@class MDLTexture;

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLLight : MDLObject
- (nonnull CGColorRef)irradianceAtPoint:(vector_float3)point;
- (nonnull CGColorRef)irradianceAtPoint:(vector_float3)point colorSpace:(nonnull CGColorSpaceRef)colorSpace;
@property (readwrite, nonatomic) MDLLightType lightType;
@property (readwrite, copy, nonatomic) NSString * _Nonnull colorSpace;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLPhysicallyPlausibleLight : MDLLight
- (void)setColorByTemperature:(float)temperature;
@property (nonatomic, nullable) CGColorRef color;
@property (readwrite, nonatomic) float lumens;
@property (readwrite, nonatomic) float innerConeAngle;
@property (readwrite, nonatomic) float outerConeAngle;
@property (readwrite, nonatomic) float attenuationStartDistance;
@property (readwrite, nonatomic) float attenuationEndDistance;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLAreaLight : MDLPhysicallyPlausibleLight
@property (readwrite, nonatomic) float areaRadius;
@property (readwrite, nonatomic) vector_float2 superEllipticPower;
@property (readwrite, nonatomic) float aspect;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLPhotometricLight : MDLPhysicallyPlausibleLight
- (nullable instancetype)initWithIESProfile:(nonnull NSURL *)URL;
- (void)generateSphericalHarmonicsFromLight:(NSUInteger)sphericalHarmonicsLevel;
- (void)generateCubemapFromLight:(NSUInteger)textureSize;
- (nonnull MDLTexture *)generateTexture:(NSUInteger)textureSize API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
@property (readonly, retain, nonatomic, nullable) MDLTexture *lightCubeMap;
@property (readonly, nonatomic) NSUInteger sphericalHarmonicsLevel;
@property (readonly, copy, nonatomic, nullable) NSData *sphericalHarmonicsCoefficients;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLLightProbe : MDLLight
- (nonnull instancetype)initWithReflectiveTexture:(nullable MDLTexture *)reflectiveTexture irradianceTexture:(nullable MDLTexture *)irradianceTexture;
- (void)generateSphericalHarmonicsFromIrradiance:(NSUInteger)sphericalHarmonicsLevel;
@property (readonly, retain, nonatomic, nullable) MDLTexture *reflectiveTexture;
@property (readonly, retain, nonatomic, nullable) MDLTexture *irradianceTexture;
@property (readonly, nonatomic) NSUInteger sphericalHarmonicsLevel;
@property (readonly, copy, nonatomic, nullable) NSData *sphericalHarmonicsCoefficients;
@end

@interface MDLLightProbe(MDLLightBaking)
+ (nullable MDLLightProbe *)lightProbeWithTextureSize:(NSInteger)textureSize forLocation:(nonnull MDLTransform *)transform lightsToConsider:(nonnull NSArray<MDLLight *> *)lightsToConsider objectsToConsider:(nonnull NSArray<MDLObject *> *)objectsToConsider reflectiveCubemap:(nullable MDLTexture *)reflectiveCubemap irradianceCubemap:(nullable MDLTexture *)irradianceCubemap;
@end

#ifdef __cplusplus
}
#endif
