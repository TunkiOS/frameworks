#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SceneKit/SCNAnimation.h>
#import <SceneKit/SCNTechnique.h>

@class SCNMaterialProperty;
/// The kinds of lights.
typedef NSString *SCNLightType __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// The same everywhere.
__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeAmbient;
/// From a point, every way.
__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeOmni;
/// One way, everywhere as strong.
__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeDirectional;
/// From a point, in a cone.
__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeSpot;
/// From a point, as a lamp's measured profile says.
__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeIES API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
/// The light around a place, as recorded.
__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeProbe API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
/// From a rectangle or another flat shape.
__attribute__((visibility("default"))) extern const SCNLightType _Nonnull SCNLightTypeArea API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
enum __attribute__((enum_extensibility(open))) SCNShadowMode : NSInteger;
typedef enum SCNShadowMode SCNShadowMode;

/// How shadows are drawn.
enum API_AVAILABLE(macos(10.10)) SCNShadowMode : NSInteger {
    /// With each thing.
    SCNShadowModeForward = 0,
    /// Over the whole picture at the end.
    SCNShadowModeDeferred = 1,
    /// From a picture that the light projects.
    SCNShadowModeModulated = 2
};
enum __attribute__((enum_extensibility(open))) SCNLightProbeType : NSInteger;
typedef enum SCNLightProbeType SCNLightProbeType;

/// What a probe records.
enum API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0)) SCNLightProbeType : NSInteger {
    /// The light that comes to a surface.
    SCNLightProbeTypeIrradiance = 0,
    /// What a mirror shows.
    SCNLightProbeTypeRadiance = 1
};
enum __attribute__((enum_extensibility(open))) SCNLightProbeUpdateType : NSInteger;
typedef enum SCNLightProbeUpdateType SCNLightProbeUpdateType;

/// When a probe records.
enum API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0)) SCNLightProbeUpdateType : NSInteger {
    /// Only when told.
    SCNLightProbeUpdateTypeNever = 0,
    /// All the time.
    SCNLightProbeUpdateTypeRealtime = 1
};
enum __attribute__((enum_extensibility(open))) SCNLightAreaType : NSInteger;
typedef enum SCNLightAreaType SCNLightAreaType;

/// The shape an area light has.
enum API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0)) SCNLightAreaType : NSInteger {
    /// A rectangle.
    SCNLightAreaTypeRectangle = 1,
    /// A polygon.
    SCNLightAreaTypePolygon = 4
};

/// A light, shining from its node along -z.
__attribute__((visibility("default")))
@interface SCNLight : NSObject <SCNAnimatable, NSCopying, NSSecureCoding>
/// Makes a light every way from a point.
+ (nonnull instancetype)light;
/// What kind it is.
@property (copy, nonatomic) SCNLightType _Nonnull type;
/// Its color.
@property (retain, nonatomic) id _Nonnull color;
/// How warm it is, in kelvins; 6500 is white.
@property (nonatomic) CGFloat temperature API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How bright it is, in lumens; 1000 is as usual.
@property (nonatomic) CGFloat intensity API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// A name to find it by.
@property (copy, nonatomic, nullable) NSString *name;
/// Whether things stop it.
@property (nonatomic) BOOL castsShadow;
/// The color of the shadows.
@property (retain, nonatomic) id _Nonnull shadowColor;
/// How soft the shadows' edges are.
@property (nonatomic) CGFloat shadowRadius;
/// How many pixels its picture of the depths has; zero leaves it to the renderer.
@property (nonatomic) CGSize shadowMapSize API_AVAILABLE(macos(10.10));
/// How finely soft edges are made.
@property (nonatomic) NSUInteger shadowSampleCount API_AVAILABLE(macos(10.10));
/// How its shadows are drawn.
@property (nonatomic) SCNShadowMode shadowMode API_AVAILABLE(macos(10.10));
/// How much a surface is kept from shading itself.
@property (nonatomic) CGFloat shadowBias API_AVAILABLE(macos(10.10));
/// Whether the near and far distances of the shadows fit the scene.
@property (nonatomic) BOOL automaticallyAdjustsShadowProjection API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How far from the camera there are shadows.
@property (nonatomic) CGFloat maximumShadowDistance API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Whether it is the back faces that cast shadows.
@property (nonatomic) BOOL forcesBackFaceCasters API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Whether the shadows fit the depths that are seen.
@property (nonatomic) BOOL sampleDistributedShadowMaps API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How many pictures of the depths there are, for near and far.
@property (nonatomic) NSUInteger shadowCascadeCount API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How those share the distance, from evenly to more for the near.
@property (nonatomic) CGFloat shadowCascadeSplittingFactor API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Half the height that is seen when nothing gets smaller with distance.
@property (nonatomic) CGFloat orthographicScale API_AVAILABLE(macos(10.10));
/// The nearest distance that counts.
@property (nonatomic) CGFloat zNear API_AVAILABLE(macos(10.10));
/// The farthest distance that counts.
@property (nonatomic) CGFloat zFar API_AVAILABLE(macos(10.10));
/// Where it starts to get weaker.
@property (nonatomic) CGFloat attenuationStartDistance API_AVAILABLE(macos(10.10));
/// Where it is over; 0 for never.
@property (nonatomic) CGFloat attenuationEndDistance API_AVAILABLE(macos(10.10));
/// How it gets weaker in between: 1 evenly, 2 faster.
@property (nonatomic) CGFloat attenuationFalloffExponent API_AVAILABLE(macos(10.10));
/// The angle of the cone within which it is full, in degrees.
@property (nonatomic) CGFloat spotInnerAngle API_AVAILABLE(macos(10.10));
/// The angle of the cone at which it is over, in degrees.
@property (nonatomic) CGFloat spotOuterAngle API_AVAILABLE(macos(10.10));
/// The file of a lamp's profile.
@property (retain, nonatomic, nullable) NSURL *IESProfileURL API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// What a probe has recorded, as spherical harmonics.
@property (readonly, copy, nonatomic) NSData * _Nonnull sphericalHarmonicsCoefficients API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// What a probe records.
@property (nonatomic) SCNLightProbeType probeType API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// When a probe records.
@property (nonatomic) SCNLightProbeUpdateType probeUpdateType API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// The size of the box a probe is for.
@property (nonatomic) simd_float3 probeExtents API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Where in the box it records.
@property (nonatomic) simd_float3 probeOffset API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Whether what it shows is moved to fit the box.
@property (nonatomic) BOOL parallaxCorrectionEnabled API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// How big that box is, in the probe's.
@property (nonatomic) simd_float3 parallaxExtentsFactor API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Where that box's middle is.
@property (nonatomic) simd_float3 parallaxCenterOffset API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// The surroundings a probe shows.
@property (readonly, nonatomic, nullable) SCNMaterialProperty *probeEnvironment API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
/// The shape of an area light.
@property (nonatomic) SCNLightAreaType areaType API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// The size of an area light.
@property (nonatomic) simd_float3 areaExtents API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// The corners of an area light that is a polygon.
@property (copy, nonatomic, nullable) NSArray<NSValue *> *areaPolygonVertices API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Whether the shape of the light is seen.
@property (nonatomic) BOOL drawsArea API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Whether an area light shines both ways.
@property (nonatomic) BOOL doubleSided API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A picture that the light goes through.
@property (readonly, nonatomic, nullable) SCNMaterialProperty *gobo API_AVAILABLE(macos(10.9));
/// The kinds of nodes it shines on.
@property (nonatomic) NSUInteger categoryBitMask API_AVAILABLE(macos(10.10));
@end

#ifdef __cplusplus
}
#endif
