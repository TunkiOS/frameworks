#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>
#import <SceneKit/SCNAnimation.h>
#import <SceneKit/SCNTechnique.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNCameraProjectionDirection : NSInteger;
typedef enum SCNCameraProjectionDirection SCNCameraProjectionDirection;

enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) SCNCameraProjectionDirection : NSInteger {
    SCNCameraProjectionDirectionVertical = 0,
    SCNCameraProjectionDirectionHorizontal = 1
};
@class SCNMaterialProperty;

__attribute__((visibility("default")))
@interface SCNCamera : NSObject <SCNAnimatable, SCNTechniqueSupport, NSCopying, NSSecureCoding>
+ (nonnull instancetype)camera;
@property (copy, nonatomic, nullable) NSString *name;
@property (nonatomic) CGFloat fieldOfView API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) SCNCameraProjectionDirection projectionDirection API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat focalLength API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat sensorHeight API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) double zNear;
@property (nonatomic) double zFar;
@property (nonatomic) BOOL automaticallyAdjustsZRange API_AVAILABLE(macos(10.9));
@property (nonatomic) BOOL usesOrthographicProjection;
@property (nonatomic) double orthographicScale API_AVAILABLE(macos(10.9));
@property (nonatomic) SCNMatrix4 projectionTransform;
- (SCNMatrix4)projectionTransformWithViewportSize:(CGSize)viewportSize API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
@property (nonatomic) BOOL wantsDepthOfField API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat focusDistance API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) NSInteger focalBlurSampleCount API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat fStop API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) NSInteger apertureBladeCount API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat motionBlurIntensity API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionIntensity API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionRadius API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionBias API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionDepthThreshold API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionNormalThreshold API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) BOOL wantsHDR API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat exposureOffset API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat averageGray API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat whitePoint API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) BOOL wantsExposureAdaptation API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat exposureAdaptationBrighteningSpeedFactor API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat exposureAdaptationDarkeningSpeedFactor API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat minimumExposure API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat maximumExposure API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat bloomThreshold API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) NSInteger bloomIterationCount API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) CGFloat bloomIterationSpread API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) CGFloat bloomIntensity API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat bloomBlurRadius API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat vignettingPower API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat vignettingIntensity API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat colorFringeStrength API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat colorFringeIntensity API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat saturation API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat contrast API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat grainIntensity API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) CGFloat grainScale API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) BOOL grainIsColored API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) CGFloat whiteBalanceTemperature API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) CGFloat whiteBalanceTint API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull colorGrading API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) NSUInteger categoryBitMask API_AVAILABLE(macos(10.10));
@end

#ifdef __cplusplus
}
#endif
