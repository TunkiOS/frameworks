#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SceneKit/SCNAnimation.h>
#import <SceneKit/SCNTechnique.h>

@class SCNMaterialProperty;
typedef NSString *SCNLightType __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeAmbient;
__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeOmni;
__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeDirectional;
__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeSpot;
__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeIES API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeProbe API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeArea API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
enum __attribute__((enum_extensibility(open))) SCNShadowMode : NSInteger;
typedef enum SCNShadowMode SCNShadowMode;

enum API_AVAILABLE(macos(10.10)) SCNShadowMode : NSInteger {
    SCNShadowModeForward = 0,
    SCNShadowModeDeferred = 1,
    SCNShadowModeModulated = 2
};
enum __attribute__((enum_extensibility(open))) SCNLightProbeType : NSInteger;
typedef enum SCNLightProbeType SCNLightProbeType;

enum API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0)) SCNLightProbeType : NSInteger {
    SCNLightProbeTypeIrradiance = 0,
    SCNLightProbeTypeRadiance = 1
};
enum __attribute__((enum_extensibility(open))) SCNLightProbeUpdateType : NSInteger;
typedef enum SCNLightProbeUpdateType SCNLightProbeUpdateType;

enum API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0)) SCNLightProbeUpdateType : NSInteger {
    SCNLightProbeUpdateTypeNever = 0,
    SCNLightProbeUpdateTypeRealtime = 1
};
enum __attribute__((enum_extensibility(open))) SCNLightAreaType : NSInteger;
typedef enum SCNLightAreaType SCNLightAreaType;

enum API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0)) SCNLightAreaType : NSInteger {
    SCNLightAreaTypeRectangle = 1,
    SCNLightAreaTypePolygon = 4
};

__attribute__((visibility("default")))
@interface SCNLight : NSObject <SCNAnimatable, NSCopying, NSSecureCoding>
+ (nonnull instancetype)light;
@property (copy, nonatomic) SCNLightType _Nonnull type;
@property (retain, nonatomic) id _Nonnull color;
@property (nonatomic) CGFloat temperature API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat intensity API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (copy, nonatomic, nullable) NSString *name;
@property (nonatomic) BOOL castsShadow;
@property (retain, nonatomic) id _Nonnull shadowColor;
@property (nonatomic) CGFloat shadowRadius;
@property (nonatomic) CGSize shadowMapSize API_AVAILABLE(macos(10.10));
@property (nonatomic) NSUInteger shadowSampleCount API_AVAILABLE(macos(10.10));
@property (nonatomic) SCNShadowMode shadowMode API_AVAILABLE(macos(10.10));
@property (nonatomic) CGFloat shadowBias API_AVAILABLE(macos(10.10));
@property (nonatomic) BOOL automaticallyAdjustsShadowProjection API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat maximumShadowDistance API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) BOOL forcesBackFaceCasters API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) BOOL sampleDistributedShadowMaps API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) NSUInteger shadowCascadeCount API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat shadowCascadeSplittingFactor API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat orthographicScale API_AVAILABLE(macos(10.10));
@property (nonatomic) CGFloat zNear API_AVAILABLE(macos(10.10));
@property (nonatomic) CGFloat zFar API_AVAILABLE(macos(10.10));
@property (nonatomic) CGFloat attenuationStartDistance API_AVAILABLE(macos(10.10));
@property (nonatomic) CGFloat attenuationEndDistance API_AVAILABLE(macos(10.10));
@property (nonatomic) CGFloat attenuationFalloffExponent API_AVAILABLE(macos(10.10));
@property (nonatomic) CGFloat spotInnerAngle API_AVAILABLE(macos(10.10));
@property (nonatomic) CGFloat spotOuterAngle API_AVAILABLE(macos(10.10));
@property (retain, nonatomic, nullable) NSURL *IESProfileURL API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (readonly, copy, nonatomic) NSData * _Nonnull sphericalHarmonicsCoefficients API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) SCNLightProbeType probeType API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) SCNLightProbeUpdateType probeUpdateType API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) simd_float3 probeExtents API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) simd_float3 probeOffset API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) BOOL parallaxCorrectionEnabled API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) simd_float3 parallaxExtentsFactor API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) simd_float3 parallaxCenterOffset API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, nonatomic, nullable) SCNMaterialProperty *probeEnvironment API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@property (nonatomic) SCNLightAreaType areaType API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) simd_float3 areaExtents API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (copy, nonatomic, nullable) NSArray<NSValue *> *areaPolygonVertices API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) BOOL drawsArea API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) BOOL doubleSided API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, nonatomic, nullable) SCNMaterialProperty *gobo API_AVAILABLE(macos(10.9));
@property (nonatomic) NSUInteger categoryBitMask API_AVAILABLE(macos(10.10));
@end

#ifdef __cplusplus
}
#endif
