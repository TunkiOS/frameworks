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

/// Which way the field of view is measured.
enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) SCNCameraProjectionDirection : NSInteger {
    /// From the bottom to the top.
    SCNCameraProjectionDirectionVertical = 0,
    /// From the left to the right.
    SCNCameraProjectionDirectionHorizontal = 1
};
@class SCNMaterialProperty;

/// What a scene is seen through, from its node along -z. Its lens is drawn with; its effects are only kept.
__attribute__((visibility("default")))
@interface SCNCamera : NSObject <SCNAnimatable, SCNTechniqueSupport, NSCopying, NSSecureCoding>
/// Makes a camera.
+ (nonnull instancetype)camera;
/// A name to find it by.
@property (copy, nonatomic, nullable) NSString *name;
/// The angle that is seen, in degrees.
@property (nonatomic) CGFloat fieldOfView API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Which way the angle is measured.
@property (nonatomic) SCNCameraProjectionDirection projectionDirection API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The lens's focal length, in millimeters, which goes with the field of view.
@property (nonatomic) CGFloat focalLength API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The height of the film, in millimeters.
@property (nonatomic) CGFloat sensorHeight API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The nearest distance that counts.
@property (nonatomic) double zNear;
/// The farthest distance that counts.
@property (nonatomic) double zFar;
/// Whether the near and far distances fit the scene.
@property (nonatomic) BOOL automaticallyAdjustsZRange API_AVAILABLE(macos(10.9));
/// Whether things are as big near as far.
@property (nonatomic) BOOL usesOrthographicProjection;
/// Half the height that is seen when nothing gets smaller with distance.
@property (nonatomic) double orthographicScale API_AVAILABLE(macos(10.9));
/// The matrix from the camera's space to the picture's; one set holds until the lens is changed.
@property (nonatomic) SCNMatrix4 projectionTransform;
/// The matrix for a picture of a size.
- (SCNMatrix4)projectionTransformWithViewportSize:(CGSize)viewportSize API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Whether what is out of focus is blurred. Kept, and not drawn.
@property (nonatomic) BOOL wantsDepthOfField API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The distance at which things are sharp.
@property (nonatomic) CGFloat focusDistance API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How finely blur is made.
@property (nonatomic) NSInteger focalBlurSampleCount API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The opening of the lens; smaller blurs more.
@property (nonatomic) CGFloat fStop API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How many sides the bright spots of the blur have.
@property (nonatomic) NSInteger apertureBladeCount API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How much movement blurs.
@property (nonatomic) CGFloat motionBlurIntensity API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How dark corners are.
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionIntensity API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How far around a point counts for its corner's dark.
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionRadius API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How much a surface is kept from darkening itself.
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionBias API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The difference in depth up to which the dark is smoothed.
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionDepthThreshold API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The difference in direction up to which the dark is smoothed.
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionNormalThreshold API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Whether light brighter than white is kept and mapped at the end.
@property (nonatomic) BOOL wantsHDR API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How much brighter the picture is, in stops.
@property (nonatomic) CGFloat exposureOffset API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// The light that comes out as middle gray.
@property (nonatomic) CGFloat averageGray API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// The light that comes out as white.
@property (nonatomic) CGFloat whitePoint API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// Whether the exposure follows the scene's light.
@property (nonatomic) BOOL wantsExposureAdaptation API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How fast it gets used to dark.
@property (nonatomic) CGFloat exposureAdaptationBrighteningSpeedFactor API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How fast it gets used to light.
@property (nonatomic) CGFloat exposureAdaptationDarkeningSpeedFactor API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// The least exposure it gets used to.
@property (nonatomic) CGFloat minimumExposure API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// The most exposure it gets used to.
@property (nonatomic) CGFloat maximumExposure API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How bright something is before it glows.
@property (nonatomic) CGFloat bloomThreshold API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How many times the glow is spread.
@property (nonatomic) NSInteger bloomIterationCount API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// How much farther each time goes.
@property (nonatomic) CGFloat bloomIterationSpread API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// How strong the glow is.
@property (nonatomic) CGFloat bloomIntensity API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How far the glow goes, in points.
@property (nonatomic) CGFloat bloomBlurRadius API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How suddenly the edges darken.
@property (nonatomic) CGFloat vignettingPower API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How dark the edges are.
@property (nonatomic) CGFloat vignettingIntensity API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How far the colors part at the edges.
@property (nonatomic) CGFloat colorFringeStrength API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How much the parted colors show.
@property (nonatomic) CGFloat colorFringeIntensity API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How strong the colors are; 0 is gray.
@property (nonatomic) CGFloat saturation API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How far light and dark are apart; 0 is as drawn.
@property (nonatomic) CGFloat contrast API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How much grain there is.
@property (nonatomic) CGFloat grainIntensity API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// How big the grain is.
@property (nonatomic) CGFloat grainScale API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Whether the grain has colors.
@property (nonatomic) BOOL grainIsColored API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// How warm the picture is.
@property (nonatomic) CGFloat whiteBalanceTemperature API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// How far the picture goes from green to magenta.
@property (nonatomic) CGFloat whiteBalanceTint API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// A table of colors that the picture's go through.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull colorGrading API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// The kinds of nodes it sees.
@property (nonatomic) NSUInteger categoryBitMask API_AVAILABLE(macos(10.10));
@end

#ifdef __cplusplus
}
#endif
