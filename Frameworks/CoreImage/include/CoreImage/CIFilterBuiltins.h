#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <TargetConditionals.h>
#include <CoreImage/CIFilter.h>

@class CIVector;
@class CIColor;
@class CIBarcodeDescriptor;
@class MLModel;

/// What a distance gradient from red mask filter can be given.
@protocol CIDistanceGradientFromRedMask <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The distance that counts as the largest.
@property (nonatomic) float maximumDistance;
@end

/// What a gaussian gradient filter can be given.
@protocol CIGaussianGradient <CIFilter>
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The first color.
@property (retain, nonatomic) CIColor * _Nonnull color0;
/// The second color.
@property (retain, nonatomic) CIColor * _Nonnull color1;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a hue saturation value gradient filter can be given.
@protocol CIHueSaturationValueGradient <CIFilter>
/// The brightness of the colors.
@property (nonatomic) float value;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How soft the edge is.
@property (nonatomic) float softness;
/// Whether noise hides the steps between colors.
@property (nonatomic) float dither;
/// The color space it works in.
@property (nonatomic, nullable) CGColorSpaceRef colorSpace;
@end

/// What a linear gradient filter can be given.
@protocol CILinearGradient <CIFilter>
/// The first point.
@property (nonatomic) CGPoint point0;
/// The second point.
@property (nonatomic) CGPoint point1;
/// The first color.
@property (retain, nonatomic) CIColor * _Nonnull color0;
/// The second color.
@property (retain, nonatomic) CIColor * _Nonnull color1;
@end

/// What a radial gradient filter can be given.
@protocol CIRadialGradient <CIFilter>
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The radius of the first color.
@property (nonatomic) float radius0;
/// The radius of the second color.
@property (nonatomic) float radius1;
/// The first color.
@property (retain, nonatomic) CIColor * _Nonnull color0;
/// The second color.
@property (retain, nonatomic) CIColor * _Nonnull color1;
@end

/// What a signed distance gradient from red mask filter can be given.
@protocol CISignedDistanceGradientFromRedMask <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The distance that counts as the largest.
@property (nonatomic) float maximumDistance;
@end

/// What a smooth linear gradient filter can be given.
@protocol CISmoothLinearGradient <CIFilter>
/// The first point.
@property (nonatomic) CGPoint point0;
/// The second point.
@property (nonatomic) CGPoint point1;
/// The first color.
@property (retain, nonatomic) CIColor * _Nonnull color0;
/// The second color.
@property (retain, nonatomic) CIColor * _Nonnull color1;
@end

/// What a sharpen luminance filter can be given.
@protocol CISharpenLuminance <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How sharp the edges are.
@property (nonatomic) float sharpness;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a unsharp mask filter can be given.
@protocol CIUnsharpMask <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How strong the effect is.
@property (nonatomic) float intensity;
@end

/// What a circular screen filter can be given.
@protocol CICircularScreen <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The width, in pixels.
@property (nonatomic) float width;
/// How sharp the edges are.
@property (nonatomic) float sharpness;
@end

/// What a CMYK halftone filter can be given.
@protocol CICMYKHalftone <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The width, in pixels.
@property (nonatomic) float width;
/// The angle, in radians.
@property (nonatomic) float angle;
/// How sharp the edges are.
@property (nonatomic) float sharpness;
/// How much gray is printed as black, from 0 to 1.
@property (nonatomic) float grayComponentReplacement;
/// How much color is left out below black, from 0 to 1.
@property (nonatomic) float underColorRemoval;
@end

/// What a dot screen filter can be given.
@protocol CIDotScreen <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
/// How sharp the edges are.
@property (nonatomic) float sharpness;
@end

/// What a hatched screen filter can be given.
@protocol CIHatchedScreen <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
/// How sharp the edges are.
@property (nonatomic) float sharpness;
@end

/// What a line screen filter can be given.
@protocol CILineScreen <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
/// How sharp the edges are.
@property (nonatomic) float sharpness;
@end

/// The inputs of a filter that works with four corners.
@protocol CIFourCoordinateGeometryFilter <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The upper left corner.
@property (nonatomic) CGPoint topLeft;
/// The upper right corner.
@property (nonatomic) CGPoint topRight;
/// The lower right corner.
@property (nonatomic) CGPoint bottomRight;
/// The lower left corner.
@property (nonatomic) CGPoint bottomLeft;
@end

/// What a bicubic scale transform filter can be given.
@protocol CIBicubicScaleTransform <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The scale.
@property (nonatomic) float scale;
/// How much more it scales across than up.
@property (nonatomic) float aspectRatio;
/// The B of the cubic that resamples.
@property (nonatomic) float parameterB;
/// The C of the cubic that resamples.
@property (nonatomic) float parameterC;
@end

/// What an edge preserve upsample filter can be given.
@protocol CIEdgePreserveUpsample <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The small image to enlarge.
@property (retain, nonatomic, nullable) CIImage *smallImage;
/// How far pixels influence each other.
@property (nonatomic) float spatialSigma;
/// How much a difference in brightness keeps them apart.
@property (nonatomic) float lumaSigma;
@end

/// What a keystone correction combined filter can be given.
@protocol CIKeystoneCorrectionCombined <CIFourCoordinateGeometryFilter>
/// The focal length of the camera, in millimeters.
@property (nonatomic) float focalLength;
@end

/// What a keystone correction horizontal filter can be given.
@protocol CIKeystoneCorrectionHorizontal <CIFourCoordinateGeometryFilter>
/// The focal length of the camera, in millimeters.
@property (nonatomic) float focalLength;
@end

/// What a keystone correction vertical filter can be given.
@protocol CIKeystoneCorrectionVertical <CIFourCoordinateGeometryFilter>
/// The focal length of the camera, in millimeters.
@property (nonatomic) float focalLength;
@end

/// What a lanczos scale transform filter can be given.
@protocol CILanczosScaleTransform <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The scale.
@property (nonatomic) float scale;
/// How much more it scales across than up.
@property (nonatomic) float aspectRatio;
@end

/// What a maximum scale transform filter can be given.
@protocol CIMaximumScaleTransform <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The scale.
@property (nonatomic) float scale;
/// How much more it scales across than up.
@property (nonatomic) float aspectRatio;
@end

/// What a perspective correction filter can be given.
@protocol CIPerspectiveCorrection <CIFourCoordinateGeometryFilter>
/// Whether the result is cut to a rectangle.
@property (nonatomic) bool crop;
@end

/// What a perspective rotate filter can be given.
@protocol CIPerspectiveRotate <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The focal length of the camera, in millimeters.
@property (nonatomic) float focalLength;
/// The turn around the horizontal axis, in radians.
@property (nonatomic) float pitch;
/// The turn around the vertical axis, in radians.
@property (nonatomic) float yaw;
/// The turn in the plane of the image, in radians.
@property (nonatomic) float roll;
@end

/// What a perspective transform filter can be given.
@protocol CIPerspectiveTransform <CIFourCoordinateGeometryFilter>
@end

/// What a perspective transform with extent filter can be given.
@protocol CIPerspectiveTransformWithExtent <CIFourCoordinateGeometryFilter>
/// The area it is about.
@property (nonatomic) CGRect extent;
@end

/// What a straighten filter can be given.
@protocol CIStraighten <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The angle, in radians.
@property (nonatomic) float angle;
@end

/// The inputs that all transitions have.
@protocol CITransitionFilter <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image that the transition ends with.
@property (retain, nonatomic, nullable) CIImage *targetImage;
/// How far along it is, from 0 to 1.
@property (nonatomic) float time;
@end

/// What an accordion fold transition filter can be given.
@protocol CIAccordionFoldTransition <CITransitionFilter>
/// The height of the part that doesn't fold.
@property (nonatomic) float bottomHeight;
/// The number of folds.
@property (nonatomic) float numberOfFolds;
/// How dark the folds' shadows are.
@property (nonatomic) float foldShadowAmount;
@end

/// What a bars swipe transition filter can be given.
@protocol CIBarsSwipeTransition <CITransitionFilter>
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
/// How far the bars are from one another.
@property (nonatomic) float barOffset;
@end

/// What a copy machine transition filter can be given.
@protocol CICopyMachineTransition <CITransitionFilter>
/// The area it is about.
@property (nonatomic) CGRect extent;
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
/// How opaque the color is.
@property (nonatomic) float opacity;
@end

/// What a disintegrate with mask transition filter can be given.
@protocol CIDisintegrateWithMaskTransition <CITransitionFilter>
/// The image whose values choose between the others.
@property (retain, nonatomic, nullable) CIImage *maskImage;
/// How soft the shadow is.
@property (nonatomic) float shadowRadius;
/// How dark the shadow is.
@property (nonatomic) float shadowDensity;
/// How far the shadow is from what casts it.
@property (nonatomic) CGPoint shadowOffset;
@end

/// What a dissolve transition filter can be given.
@protocol CIDissolveTransition <CITransitionFilter>
@end

/// What a flash transition filter can be given.
@protocol CIFlashTransition <CITransitionFilter>
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The area it is about.
@property (nonatomic) CGRect extent;
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
/// How far the rays reach.
@property (nonatomic) float maxStriationRadius;
/// How strong the rays are.
@property (nonatomic) float striationStrength;
/// How much the rays differ from what is between them.
@property (nonatomic) float striationContrast;
/// When the flash begins to fade.
@property (nonatomic) float fadeThreshold;
@end

/// What a mod transition filter can be given.
@protocol CIModTransition <CITransitionFilter>
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How dense the holes are.
@property (nonatomic) float compression;
@end

/// What a page curl transition filter can be given.
@protocol CIPageCurlTransition <CITransitionFilter>
/// What is on the back of the page.
@property (retain, nonatomic, nullable) CIImage *backsideImage;
/// The image that gives the shine.
@property (retain, nonatomic, nullable) CIImage *shadingImage;
/// The area it is about.
@property (nonatomic) CGRect extent;
/// The angle, in radians.
@property (nonatomic) float angle;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a page curl with shadow transition filter can be given.
@protocol CIPageCurlWithShadowTransition <CITransitionFilter>
/// What is on the back of the page.
@property (retain, nonatomic, nullable) CIImage *backsideImage;
/// The area it is about.
@property (nonatomic) CGRect extent;
/// The angle, in radians.
@property (nonatomic) float angle;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How large the shadow is.
@property (nonatomic) float shadowSize;
/// How strong the shadows are changed.
@property (nonatomic) float shadowAmount;
/// The area the shadow may fall on.
@property (nonatomic) CGRect shadowExtent;
@end

/// What a ripple transition filter can be given.
@protocol CIRippleTransition <CITransitionFilter>
/// The image that gives the shine.
@property (retain, nonatomic, nullable) CIImage *shadingImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The area it is about.
@property (nonatomic) CGRect extent;
/// The width, in pixels.
@property (nonatomic) float width;
/// The scale.
@property (nonatomic) float scale;
@end

/// What a swipe transition filter can be given.
@protocol CISwipeTransition <CITransitionFilter>
/// The area it is about.
@property (nonatomic) CGRect extent;
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
/// How opaque the color is.
@property (nonatomic) float opacity;
@end

/// The inputs of a filter that lays one image over another.
@protocol CICompositeOperation <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image below.
@property (retain, nonatomic, nullable) CIImage *backgroundImage;
@end

/// What a color absolute difference filter can be given.
@protocol CIColorAbsoluteDifference <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image to compare with.
@property (retain, nonatomic, nullable) CIImage *inputImage2;
@end

/// What a color clamp filter can be given.
@protocol CIColorClamp <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The least value of each component.
@property (retain, nonatomic) CIVector * _Nonnull minComponents;
/// The greatest value of each component.
@property (retain, nonatomic) CIVector * _Nonnull maxComponents;
@end

/// What a color controls filter can be given.
@protocol CIColorControls <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How colorful the result is, where 1 is no change.
@property (nonatomic) float saturation;
/// What is added to the colors.
@property (nonatomic) float brightness;
/// How far apart light and dark are, where 1 is no change.
@property (nonatomic) float contrast;
@end

/// What a color matrix filter can be given.
@protocol CIColorMatrix <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// What red takes from each component.
@property (retain, nonatomic) CIVector * _Nonnull RVector;
/// What green takes from each component.
@property (retain, nonatomic) CIVector * _Nonnull GVector;
/// What blue takes from each component.
@property (retain, nonatomic) CIVector * _Nonnull BVector;
/// What alpha takes from each component.
@property (retain, nonatomic) CIVector * _Nonnull AVector;
/// What is added to each component.
@property (retain, nonatomic) CIVector * _Nonnull biasVector;
@end

/// What a color polynomial filter can be given.
@protocol CIColorPolynomial <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The factors that give red.
@property (retain, nonatomic) CIVector * _Nonnull redCoefficients;
/// The factors that give green.
@property (retain, nonatomic) CIVector * _Nonnull greenCoefficients;
/// The factors that give blue.
@property (retain, nonatomic) CIVector * _Nonnull blueCoefficients;
/// The factors that give alpha.
@property (retain, nonatomic) CIVector * _Nonnull alphaCoefficients;
@end

/// What a color threshold filter can be given.
@protocol CIColorThreshold <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The value that divides dark from light.
@property (nonatomic) float threshold;
@end

/// What a color threshold otsu filter can be given.
@protocol CIColorThresholdOtsu <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a depth to disparity filter can be given.
@protocol CIDepthToDisparity <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a disparity to depth filter can be given.
@protocol CIDisparityToDepth <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What an exposure adjust filter can be given.
@protocol CIExposureAdjust <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The change of exposure, in stops.
@property (nonatomic) float EV;
@end

/// What a gamma adjust filter can be given.
@protocol CIGammaAdjust <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The exponent.
@property (nonatomic) float power;
@end

/// What a hue adjust filter can be given.
@protocol CIHueAdjust <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The angle, in radians.
@property (nonatomic) float angle;
@end

/// What a linear to SRGB tone curve filter can be given.
@protocol CILinearToSRGBToneCurve <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a SRGB tone curve to linear filter can be given.
@protocol CISRGBToneCurveToLinear <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a system tone map filter can be given.
@protocol CISystemToneMap <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How much brighter than white the display can be.
@property (nonatomic) float displayHeadroom;
/// The range of brightness that is wanted.
@property (retain, nonatomic, nullable) CIDynamicRangeOption preferredDynamicRange;
@end

/// What a temperature and tint filter can be given.
@protocol CITemperatureAndTint <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The white that the image has now.
@property (retain, nonatomic) CIVector * _Nonnull neutral;
/// The white that it is to have.
@property (retain, nonatomic) CIVector * _Nonnull targetNeutral;
@end

/// What a tone curve filter can be given.
@protocol CIToneCurve <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The first point.
@property (nonatomic) CGPoint point0;
/// The second point.
@property (nonatomic) CGPoint point1;
/// The third point.
@property (nonatomic) CGPoint point2;
/// The fourth point.
@property (nonatomic) CGPoint point3;
/// The fifth point.
@property (nonatomic) CGPoint point4;
/// Whether it goes on beyond 0 and 1.
@property (nonatomic) bool extrapolate API_AVAILABLE(macos(26.0));
@end

/// What a tone map headroom filter can be given.
@protocol CIToneMapHeadroom <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How much brighter than white the image is.
@property (nonatomic) float sourceHeadroom;
/// How much brighter than white the result may be.
@property (nonatomic) float targetHeadroom;
@end

/// What a vibrance filter can be given.
@protocol CIVibrance <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How strong the effect is.
@property (nonatomic) float amount;
@end

/// What a white point adjust filter can be given.
@protocol CIWhitePointAdjust <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
@end

/// What a color cross polynomial filter can be given.
@protocol CIColorCrossPolynomial <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The factors that give red.
@property (retain, nonatomic) CIVector * _Nonnull redCoefficients;
/// The factors that give green.
@property (retain, nonatomic) CIVector * _Nonnull greenCoefficients;
/// The factors that give blue.
@property (retain, nonatomic) CIVector * _Nonnull blueCoefficients;
@end

/// What a color cube filter can be given.
@protocol CIColorCube <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The number of steps along each edge of the table.
@property (nonatomic) float cubeDimension;
/// The colors of the table, as floating-point RGBA.
@property (retain, nonatomic) NSData * _Nonnull cubeData;
/// Whether it goes on beyond 0 and 1.
@property (nonatomic) bool extrapolate API_AVAILABLE(macos(13.0));
@end

/// What a color cubes mixed with mask filter can be given.
@protocol CIColorCubesMixedWithMask <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image whose values choose between the others.
@property (retain, nonatomic, nullable) CIImage *maskImage;
/// The number of steps along each edge of the table.
@property (nonatomic) float cubeDimension;
/// The colors of the first table.
@property (retain, nonatomic) NSData * _Nonnull cube0Data;
/// The colors of the second table.
@property (retain, nonatomic) NSData * _Nonnull cube1Data;
/// The color space it works in.
@property (nonatomic, nullable) CGColorSpaceRef colorSpace;
/// Whether it goes on beyond 0 and 1.
@property (nonatomic) bool extrapolate API_AVAILABLE(macos(13.0));
@end

/// What a color cube with color space filter can be given.
@protocol CIColorCubeWithColorSpace <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The number of steps along each edge of the table.
@property (nonatomic) float cubeDimension;
/// The colors of the table, as floating-point RGBA.
@property (retain, nonatomic) NSData * _Nonnull cubeData;
/// Whether it goes on beyond 0 and 1.
@property (nonatomic) bool extrapolate API_AVAILABLE(macos(13.0));
/// The color space it works in.
@property (nonatomic, nullable) CGColorSpaceRef colorSpace;
@end

/// What a color curves filter can be given.
@protocol CIColorCurves <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The values of the curves, as floating-point RGB.
@property (retain, nonatomic) NSData * _Nonnull curvesData;
/// The least and greatest value that the curves cover.
@property (retain, nonatomic) CIVector * _Nonnull curvesDomain;
/// The color space it works in.
@property (nonatomic, nullable) CGColorSpaceRef colorSpace;
@end

/// What a color invert filter can be given.
@protocol CIColorInvert <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a color map filter can be given.
@protocol CIColorMap <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image whose colors replace the brightness.
@property (retain, nonatomic, nullable) CIImage *gradientImage;
@end

/// What a color monochrome filter can be given.
@protocol CIColorMonochrome <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
/// How strong the effect is.
@property (nonatomic) float intensity;
@end

/// What a color posterize filter can be given.
@protocol CIColorPosterize <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The number of levels that each component keeps.
@property (nonatomic) float levels;
@end

/// What a convert lab filter can be given.
@protocol CIConvertLab <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// Whether the values are brought into 0 to 1.
@property (nonatomic) bool normalize;
@end

/// What a dither filter can be given.
@protocol CIDither <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How strong the effect is.
@property (nonatomic) float intensity;
@end

/// What a document enhancer filter can be given.
@protocol CIDocumentEnhancer <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How strong the effect is.
@property (nonatomic) float amount;
@end

/// What a false color filter can be given.
@protocol CIFalseColor <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The first color.
@property (retain, nonatomic) CIColor * _Nonnull color0;
/// The second color.
@property (retain, nonatomic) CIColor * _Nonnull color1;
@end

/// What a lab delta e filter can be given.
@protocol CILabDeltaE <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image to compare with.
@property (retain, nonatomic, nullable) CIImage *image2;
@end

/// What a mask to alpha filter can be given.
@protocol CIMaskToAlpha <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a maximum component filter can be given.
@protocol CIMaximumComponent <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a minimum component filter can be given.
@protocol CIMinimumComponent <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a palette centroid filter can be given.
@protocol CIPaletteCentroid <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image that holds the palette.
@property (retain, nonatomic, nullable) CIImage *paletteImage;
/// Whether colors are compared as the eye sees them.
@property (nonatomic) bool perceptual;
@end

/// What a palettize filter can be given.
@protocol CIPalettize <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image that holds the palette.
@property (retain, nonatomic, nullable) CIImage *paletteImage;
/// Whether colors are compared as the eye sees them.
@property (nonatomic) bool perceptual;
@end

/// The inputs that all photo effect filters have.
@protocol CIPhotoEffect <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// Whether it goes on beyond 0 and 1.
@property (nonatomic) bool extrapolate API_AVAILABLE(macos(14.0));
@end

/// What a sepia tone filter can be given.
@protocol CISepiaTone <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How strong the effect is.
@property (nonatomic) float intensity;
@end

/// What a thermal filter can be given.
@protocol CIThermal <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a vignette filter can be given.
@protocol CIVignette <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How strong the effect is.
@property (nonatomic) float intensity;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a vignette effect filter can be given.
@protocol CIVignetteEffect <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How strong the effect is.
@property (nonatomic) float intensity;
/// How gradually the effect sets in.
@property (nonatomic) float falloff;
@end

/// What a x ray filter can be given.
@protocol CIXRay <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a bump distortion filter can be given.
@protocol CIBumpDistortion <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// The scale.
@property (nonatomic) float scale;
@end

/// What a bump distortion linear filter can be given.
@protocol CIBumpDistortionLinear <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The scale.
@property (nonatomic) float scale;
@end

/// What a circle splash distortion filter can be given.
@protocol CICircleSplashDistortion <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a circular wrap filter can be given.
@protocol CICircularWrap <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// The angle, in radians.
@property (nonatomic) float angle;
@end

/// What a displacement distortion filter can be given.
@protocol CIDisplacementDistortion <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image that says how far each pixel moves.
@property (retain, nonatomic, nullable) CIImage *displacementImage;
/// The scale.
@property (nonatomic) float scale;
@end

/// What a droste filter can be given.
@protocol CIDroste <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// One corner of the inner frame.
@property (nonatomic) CGPoint insetPoint0;
/// The opposite corner of the inner frame.
@property (nonatomic) CGPoint insetPoint1;
/// The number of spirals.
@property (nonatomic) float strands;
/// How often the image repeats.
@property (nonatomic) float periodicity;
/// The turn, in radians.
@property (nonatomic) float rotation;
/// How far it is zoomed in.
@property (nonatomic) float zoom;
@end

/// What a glass distortion filter can be given.
@protocol CIGlassDistortion <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image that gives the glass its relief.
@property (retain, nonatomic, nullable) CIImage *textureImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The scale.
@property (nonatomic) float scale;
@end

/// What a glass lozenge filter can be given.
@protocol CIGlassLozenge <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The first point.
@property (nonatomic) CGPoint point0;
/// The second point.
@property (nonatomic) CGPoint point1;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How strongly the glass bends light.
@property (nonatomic) float refraction;
@end

/// What a hole distortion filter can be given.
@protocol CIHoleDistortion <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a light tunnel filter can be given.
@protocol CILightTunnel <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The turn, in radians.
@property (nonatomic) float rotation;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a nine part stretched filter can be given.
@protocol CINinePartStretched <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The lower left corner of the middle part.
@property (nonatomic) CGPoint breakpoint0;
/// The upper right corner of the middle part.
@property (nonatomic) CGPoint breakpoint1;
/// By how much the image grows.
@property (nonatomic) CGPoint growAmount;
@end

/// What a nine part tiled filter can be given.
@protocol CINinePartTiled <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The lower left corner of the middle part.
@property (nonatomic) CGPoint breakpoint0;
/// The upper right corner of the middle part.
@property (nonatomic) CGPoint breakpoint1;
/// By how much the image grows.
@property (nonatomic) CGPoint growAmount;
/// Whether every other row is upside down.
@property (nonatomic) bool flipYTiles;
@end

/// What a pinch distortion filter can be given.
@protocol CIPinchDistortion <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// The scale.
@property (nonatomic) float scale;
@end

/// What a stretch crop filter can be given.
@protocol CIStretchCrop <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The size, in pixels.
@property (nonatomic) CGPoint size;
/// How much is cut off rather than squeezed.
@property (nonatomic) float cropAmount;
/// How much the middle is stretched.
@property (nonatomic) float centerStretchAmount;
@end

/// What a torus lens distortion filter can be given.
@protocol CITorusLensDistortion <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// The width, in pixels.
@property (nonatomic) float width;
/// How strongly the glass bends light.
@property (nonatomic) float refraction;
@end

/// What a twirl distortion filter can be given.
@protocol CITwirlDistortion <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// The angle, in radians.
@property (nonatomic) float angle;
@end

/// What a vortex distortion filter can be given.
@protocol CIVortexDistortion <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// The angle, in radians.
@property (nonatomic) float angle;
@end

/// What an affine clamp filter can be given.
@protocol CIAffineClamp <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The transform, an NSAffineTransform or a value.
@property (nonatomic) CGAffineTransform transform;
@end

/// What an affine tile filter can be given.
@protocol CIAffineTile <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The transform, an NSAffineTransform or a value.
@property (nonatomic) CGAffineTransform transform;
@end

/// What an eightfold reflected tile filter can be given.
@protocol CIEightfoldReflectedTile <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
@end

/// What a fourfold reflected tile filter can be given.
@protocol CIFourfoldReflectedTile <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
/// The sharp angle of the tile, in radians.
@property (nonatomic) float acuteAngle;
@end

/// What a fourfold rotated tile filter can be given.
@protocol CIFourfoldRotatedTile <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
@end

/// What a fourfold translated tile filter can be given.
@protocol CIFourfoldTranslatedTile <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
/// The sharp angle of the tile, in radians.
@property (nonatomic) float acuteAngle;
@end

/// What a glide reflected tile filter can be given.
@protocol CIGlideReflectedTile <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
@end

/// What a kaleidoscope filter can be given.
@protocol CIKaleidoscope <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The number of parts.
@property (nonatomic) NSInteger count;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
@end

/// What an op tile filter can be given.
@protocol CIOpTile <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The scale.
@property (nonatomic) float scale;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
@end

/// What a parallelogram tile filter can be given.
@protocol CIParallelogramTile <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The sharp angle of the tile, in radians.
@property (nonatomic) float acuteAngle;
/// The width, in pixels.
@property (nonatomic) float width;
@end

/// What a perspective tile filter can be given.
@protocol CIPerspectiveTile <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The upper left corner.
@property (nonatomic) CGPoint topLeft;
/// The upper right corner.
@property (nonatomic) CGPoint topRight;
/// The lower right corner.
@property (nonatomic) CGPoint bottomRight;
/// The lower left corner.
@property (nonatomic) CGPoint bottomLeft;
@end

/// What a sixfold reflected tile filter can be given.
@protocol CISixfoldReflectedTile <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
@end

/// What a sixfold rotated tile filter can be given.
@protocol CISixfoldRotatedTile <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
@end

/// What a triangle kaleidoscope filter can be given.
@protocol CITriangleKaleidoscope <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// A corner of the triangle.
@property (nonatomic) CGPoint point;
/// The size, in pixels.
@property (nonatomic) float size;
/// The turn, in radians.
@property (nonatomic) float rotation;
/// How quickly the colors fade outwards.
@property (nonatomic) float decay;
@end

/// What a triangle tile filter can be given.
@protocol CITriangleTile <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
@end

/// What a twelvefold reflected tile filter can be given.
@protocol CITwelvefoldReflectedTile <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The angle, in radians.
@property (nonatomic) float angle;
/// The width, in pixels.
@property (nonatomic) float width;
@end

/// What an attributed text image generator filter can be given.
@protocol CIAttributedTextImageGenerator <CIFilter>
/// The text to draw.
@property (retain, nonatomic) NSAttributedString * _Nonnull text;
/// The number of pixels for a point.
@property (nonatomic) float scaleFactor;
/// The room around the text, in pixels.
@property (nonatomic) float padding API_AVAILABLE(macos(13.0));
@end

/// What an aztec code generator filter can be given.
@protocol CIAztecCodeGenerator <CIFilter>
/// The bytes to encode.
@property (retain, nonatomic) NSData * _Nonnull message;
/// How much of the code may be damaged.
@property (nonatomic) float correctionLevel;
/// The number of layers, or 0 for as many as it takes.
@property (nonatomic) float layers;
/// Whether the compact form is used.
@property (nonatomic) float compactStyle;
@end

/// What a barcode generator filter can be given.
@protocol CIBarcodeGenerator <CIFilter>
/// The code to draw.
@property (retain, nonatomic) CIBarcodeDescriptor * _Nonnull barcodeDescriptor;
@end

/// What a blurred rectangle generator filter can be given.
@protocol CIBlurredRectangleGenerator <CIFilter>
/// The area it is about.
@property (nonatomic) CGRect extent;
/// How soft the edge is, in pixels.
@property (nonatomic) float sigma;
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
@end

/// What a blurred rounded rectangle generator filter can be given.
@protocol CIBlurredRoundedRectangleGenerator <CIFilter>
/// The area it is about.
@property (nonatomic) CGRect extent;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How gently the corners go over into the sides.
@property (nonatomic) float smoothness;
/// How soft the edge is, in pixels.
@property (nonatomic) float sigma;
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
@end

/// What a checkerboard generator filter can be given.
@protocol CICheckerboardGenerator <CIFilter>
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The first color.
@property (retain, nonatomic) CIColor * _Nonnull color0;
/// The second color.
@property (retain, nonatomic) CIColor * _Nonnull color1;
/// The width, in pixels.
@property (nonatomic) float width;
/// How sharp the edges are.
@property (nonatomic) float sharpness;
@end

/// What a code128 barcode generator filter can be given.
@protocol CICode128BarcodeGenerator <CIFilter>
/// The bytes to encode.
@property (retain, nonatomic) NSData * _Nonnull message;
/// The empty room at the sides, in modules.
@property (nonatomic) float quietSpace;
/// The height of the bars, in pixels.
@property (nonatomic) float barcodeHeight;
@end

/// What a lenticular halo generator filter can be given.
@protocol CILenticularHaloGenerator <CIFilter>
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
/// The radius of the halo.
@property (nonatomic) float haloRadius;
/// The width of the halo.
@property (nonatomic) float haloWidth;
/// How much the halo's colors overlap.
@property (nonatomic) float haloOverlap;
/// How strong the rays are.
@property (nonatomic) float striationStrength;
/// How much the rays differ from what is between them.
@property (nonatomic) float striationContrast;
/// How far along it is, from 0 to 1.
@property (nonatomic) float time;
@end

/// What a mesh generator filter can be given.
@protocol CIMeshGenerator <CIFilter>
/// The width, in pixels.
@property (nonatomic) float width;
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
/// The lines to draw, as vectors of two points.
@property (retain, nonatomic) NSArray * _Nonnull mesh;
@end

/// What a PDF417 barcode generator filter can be given.
@protocol CIPDF417BarcodeGenerator <CIFilter>
/// The bytes to encode.
@property (retain, nonatomic) NSData * _Nonnull message;
/// The minimum width, in pixels.
@property (nonatomic) float minWidth;
/// The maximum width, in pixels.
@property (nonatomic) float maxWidth;
/// The minimum height, in pixels.
@property (nonatomic) float minHeight;
/// The maximum height, in pixels.
@property (nonatomic) float maxHeight;
/// The number of columns that hold data.
@property (nonatomic) float dataColumns;
/// The number of rows.
@property (nonatomic) float rows;
/// The shape that is wanted, as width by height.
@property (nonatomic) float preferredAspectRatio;
/// How the bytes are packed.
@property (nonatomic) float compactionMode;
/// Whether the compact form is used.
@property (nonatomic) float compactStyle;
/// How much of the code may be damaged.
@property (nonatomic) float correctionLevel;
/// Whether the packing is named even where it needn't be.
@property (nonatomic) float alwaysSpecifyCompaction;
@end

/// What a QR code generator filter can be given.
@protocol CIQRCodeGenerator <CIFilter>
/// The bytes to encode.
@property (retain, nonatomic) NSData * _Nonnull message;
/// How much of the code may be damaged.
@property (retain, nonatomic) NSString * _Nonnull correctionLevel;
@end

/// What a random generator filter can be given.
@protocol CIRandomGenerator <CIFilter>
@end

/// What a rounded QR code generator filter can be given.
@protocol CIRoundedQRCodeGenerator <CIFilter>
/// The bytes to encode.
@property (retain, nonatomic) NSData * _Nonnull message;
/// How much of the code may be damaged.
@property (retain, nonatomic) NSString * _Nonnull correctionLevel;
/// The scale.
@property (nonatomic) float scale;
/// How round the corner marks are.
@property (nonatomic) NSInteger roundedMarkers;
/// Whether the dots are round.
@property (nonatomic) bool roundedData;
/// The part of the middle that is left free.
@property (nonatomic) float centerSpaceSize;
/// The first color.
@property (retain, nonatomic) CIColor * _Nonnull color0;
/// The second color.
@property (retain, nonatomic) CIColor * _Nonnull color1;
@end

/// What a rounded rectangle generator filter can be given.
@protocol CIRoundedRectangleGenerator <CIFilter>
/// The area it is about.
@property (nonatomic) CGRect extent;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How gently the corners go over into the sides.
@property (nonatomic) float smoothness API_AVAILABLE(macos(26.0));
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
@end

/// What a rounded rectangle stroke generator filter can be given.
@protocol CIRoundedRectangleStrokeGenerator <CIFilter>
/// The area it is about.
@property (nonatomic) CGRect extent;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How gently the corners go over into the sides.
@property (nonatomic) float smoothness API_AVAILABLE(macos(26.0));
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
/// The width, in pixels.
@property (nonatomic) float width;
@end

/// What a star shine generator filter can be given.
@protocol CIStarShineGenerator <CIFilter>
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How large the cross is.
@property (nonatomic) float crossScale;
/// The turn of the cross, in radians.
@property (nonatomic) float crossAngle;
/// How opaque the cross is.
@property (nonatomic) float crossOpacity;
/// How thick the cross is.
@property (nonatomic) float crossWidth;
/// How far the light reaches along the cross.
@property (nonatomic) float epsilon;
@end

/// What a stripes generator filter can be given.
@protocol CIStripesGenerator <CIFilter>
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The first color.
@property (retain, nonatomic) CIColor * _Nonnull color0;
/// The second color.
@property (retain, nonatomic) CIColor * _Nonnull color1;
/// The width, in pixels.
@property (nonatomic) float width;
/// How sharp the edges are.
@property (nonatomic) float sharpness;
@end

/// What a sunbeams generator filter can be given.
@protocol CISunbeamsGenerator <CIFilter>
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
/// The radius of the sun.
@property (nonatomic) float sunRadius;
/// How far the rays reach.
@property (nonatomic) float maxStriationRadius;
/// How strong the rays are.
@property (nonatomic) float striationStrength;
/// How much the rays differ from what is between them.
@property (nonatomic) float striationContrast;
/// How far along it is, from 0 to 1.
@property (nonatomic) float time;
@end

/// What a text image generator filter can be given.
@protocol CITextImageGenerator <CIFilter>
/// The text to draw.
@property (retain, nonatomic) NSString * _Nonnull text;
/// The name of the font.
@property (retain, nonatomic) NSString * _Nonnull fontName;
/// The size of the font, in points.
@property (nonatomic) float fontSize;
/// The number of pixels for a point.
@property (nonatomic) float scaleFactor;
/// The room around the text, in pixels.
@property (nonatomic) float padding API_AVAILABLE(macos(13.0));
@end

/// What a blend with mask filter can be given.
@protocol CIBlendWithMask <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image below.
@property (retain, nonatomic, nullable) CIImage *backgroundImage;
/// The image whose values choose between the others.
@property (retain, nonatomic, nullable) CIImage *maskImage;
@end

/// What a bloom filter can be given.
@protocol CIBloom <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How strong the effect is.
@property (nonatomic) float intensity;
@end

/// What a canny edge detector filter can be given.
@protocol CICannyEdgeDetector <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How much the image is blurred first.
@property (nonatomic) float gaussianSigma;
/// Whether colors are compared as the eye sees them.
@property (nonatomic) bool perceptual;
/// The value from which something is an edge.
@property (nonatomic) float thresholdHigh;
/// The value below which nothing is an edge.
@property (nonatomic) float thresholdLow;
/// How often edges are followed into weaker ones.
@property (nonatomic) NSInteger hysteresisPasses;
@end

/// What a comic effect filter can be given.
@protocol CIComicEffect <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a convolution filter can be given.
@protocol CIConvolution <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The factors for the pixels around each one.
@property (retain, nonatomic) CIVector * _Nonnull weights;
/// What is added to the sum.
@property (nonatomic) float bias;
@end

/// What a core ML model filter can be given.
@protocol CICoreMLModel <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The model to run.
@property (retain, nonatomic) MLModel * _Nonnull model;
/// Which of the model's outputs is used.
@property (nonatomic) float headIndex;
/// Whether the output is brought to a sum of 1.
@property (nonatomic) bool softmaxNormalization;
@end

/// What a crystallize filter can be given.
@protocol CICrystallize <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
@end

/// What a depth of field filter can be given.
@protocol CIDepthOfField <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The first point.
@property (nonatomic) CGPoint point0;
/// The second point.
@property (nonatomic) CGPoint point1;
/// How colorful the result is, where 1 is no change.
@property (nonatomic) float saturation;
/// The radius of the sharpening.
@property (nonatomic) float unsharpMaskRadius;
/// The strength of the sharpening.
@property (nonatomic) float unsharpMaskIntensity;
/// How much what is out of focus is blurred.
@property (nonatomic) float radius;
@end

/// What an edges filter can be given.
@protocol CIEdges <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How strong the effect is.
@property (nonatomic) float intensity;
@end

/// What an edge work filter can be given.
@protocol CIEdgeWork <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a gabor gradients filter can be given.
@protocol CIGaborGradients <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a gloom filter can be given.
@protocol CIGloom <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How strong the effect is.
@property (nonatomic) float intensity;
@end

/// What a height field from mask filter can be given.
@protocol CIHeightFieldFromMask <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a hexagonal pixellate filter can be given.
@protocol CIHexagonalPixellate <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The scale.
@property (nonatomic) float scale;
@end

/// What a highlight shadow adjust filter can be given.
@protocol CIHighlightShadowAdjust <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How strong the shadows are changed.
@property (nonatomic) float shadowAmount;
/// How strongly bright parts are changed.
@property (nonatomic) float highlightAmount;
@end

/// What a line overlay filter can be given.
@protocol CILineOverlay <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How much noise is removed first.
@property (nonatomic) float NRNoiseLevel;
/// How much it is sharpened after that.
@property (nonatomic) float NRSharpness;
/// How strongly edges are looked for.
@property (nonatomic) float edgeIntensity;
/// The value that divides dark from light.
@property (nonatomic) float threshold;
/// How far apart light and dark are, where 1 is no change.
@property (nonatomic) float contrast;
@end

/// What a mix filter can be given.
@protocol CIMix <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image below.
@property (retain, nonatomic, nullable) CIImage *backgroundImage;
/// How strong the effect is.
@property (nonatomic) float amount;
@end

/// What a person segmentation filter can be given.
@protocol CIPersonSegmentation <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How carefully it looks: 0 is best and 2 fastest.
@property (nonatomic) NSUInteger qualityLevel;
@end

/// What a pixellate filter can be given.
@protocol CIPixellate <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// The scale.
@property (nonatomic) float scale;
@end

/// What a pointillize filter can be given.
@protocol CIPointillize <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
@end

/// What a saliency map filter can be given.
@protocol CISaliencyMap <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a shaded material filter can be given.
@protocol CIShadedMaterial <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image that gives the shine.
@property (retain, nonatomic, nullable) CIImage *shadingImage;
/// The scale.
@property (nonatomic) float scale;
@end

/// What a sobel gradients filter can be given.
@protocol CISobelGradients <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a spot color filter can be given.
@protocol CISpotColor <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The color to replace, number 1.
@property (retain, nonatomic) CIColor * _Nonnull centerColor1;
/// What color 1 becomes.
@property (retain, nonatomic) CIColor * _Nonnull replacementColor1;
/// How near a color must be to color 1.
@property (nonatomic) float closeness1;
/// The contrast of what replaces color 1.
@property (nonatomic) float contrast1;
/// The color to replace, number 2.
@property (retain, nonatomic) CIColor * _Nonnull centerColor2;
/// What color 2 becomes.
@property (retain, nonatomic) CIColor * _Nonnull replacementColor2;
/// How near a color must be to color 2.
@property (nonatomic) float closeness2;
/// The contrast of what replaces color 2.
@property (nonatomic) float contrast2;
/// The color to replace, number 3.
@property (retain, nonatomic) CIColor * _Nonnull centerColor3;
/// What color 3 becomes.
@property (retain, nonatomic) CIColor * _Nonnull replacementColor3;
/// How near a color must be to color 3.
@property (nonatomic) float closeness3;
/// The contrast of what replaces color 3.
@property (nonatomic) float contrast3;
@end

/// What a spot light filter can be given.
@protocol CISpotLight <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// Where the light is.
@property (retain, nonatomic) CIVector * _Nonnull lightPosition;
/// What the light points at.
@property (retain, nonatomic) CIVector * _Nonnull lightPointsAt;
/// What is added to the colors.
@property (nonatomic) float brightness;
/// How narrow the light is.
@property (nonatomic) float concentration;
/// The color.
@property (retain, nonatomic) CIColor * _Nonnull color;
@end

/// What a bokeh blur filter can be given.
@protocol CIBokehBlur <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// How strong the ring of each spot is.
@property (nonatomic) float ringAmount;
/// How wide the ring of each spot is.
@property (nonatomic) float ringSize;
/// How soft the edge is.
@property (nonatomic) float softness;
@end

/// What a box blur filter can be given.
@protocol CIBoxBlur <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a disc blur filter can be given.
@protocol CIDiscBlur <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a gaussian blur filter can be given.
@protocol CIGaussianBlur <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a masked variable blur filter can be given.
@protocol CIMaskedVariableBlur <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The image that says how much each pixel is blurred.
@property (retain, nonatomic, nullable) CIImage *mask;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a median filter can be given.
@protocol CIMedian <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
@end

/// What a morphology gradient filter can be given.
@protocol CIMorphologyGradient <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a morphology maximum filter can be given.
@protocol CIMorphologyMaximum <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a morphology minimum filter can be given.
@protocol CIMorphologyMinimum <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
@end

/// What a morphology rectangle maximum filter can be given.
@protocol CIMorphologyRectangleMaximum <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The width, in pixels.
@property (nonatomic) float width;
/// The height, in pixels.
@property (nonatomic) float height;
@end

/// What a morphology rectangle minimum filter can be given.
@protocol CIMorphologyRectangleMinimum <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The width, in pixels.
@property (nonatomic) float width;
/// The height, in pixels.
@property (nonatomic) float height;
@end

/// What a motion blur filter can be given.
@protocol CIMotionBlur <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// How far the effect reaches, in pixels.
@property (nonatomic) float radius;
/// The angle, in radians.
@property (nonatomic) float angle;
@end

/// What a noise reduction filter can be given.
@protocol CINoiseReduction <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The difference that counts as noise.
@property (nonatomic) float noiseLevel;
/// How sharp the edges are.
@property (nonatomic) float sharpness;
@end

/// What a zoom blur filter can be given.
@protocol CIZoomBlur <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The middle of the effect.
@property (nonatomic) CGPoint center;
/// How strong the effect is.
@property (nonatomic) float amount;
@end

/// The inputs of a filter that sums up an area.
@protocol CIAreaReductionFilter <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The area it is about.
@property (nonatomic) CGRect extent;
@end

/// What an area average filter can be given.
@protocol CIAreaAverage <CIAreaReductionFilter>
@end

/// What an area average maximum red filter can be given.
@protocol CIAreaAverageMaximumRed <CIAreaReductionFilter>
@end

/// What an area bounds red filter can be given.
@protocol CIAreaBoundsRed <CIAreaReductionFilter>
@end

/// What an area histogram filter can be given.
@protocol CIAreaHistogram <CIAreaReductionFilter>
/// What the counts are multiplied by.
@property (nonatomic) float scale;
/// The number of steps.
@property (nonatomic) NSInteger count;
@end

/// What an area logarithmic histogram filter can be given.
@protocol CIAreaLogarithmicHistogram <CIAreaReductionFilter>
/// What the counts are multiplied by.
@property (nonatomic) float scale;
/// The number of steps.
@property (nonatomic) NSInteger count;
/// The darkest value it counts, in stops.
@property (nonatomic) float minimumStop;
/// The brightest value it counts, in stops.
@property (nonatomic) float maximumStop;
@end

/// What an area maximum filter can be given.
@protocol CIAreaMaximum <CIAreaReductionFilter>
@end

/// What an area maximum alpha filter can be given.
@protocol CIAreaMaximumAlpha <CIAreaReductionFilter>
@end

/// What an area minimum filter can be given.
@protocol CIAreaMinimum <CIAreaReductionFilter>
@end

/// What an area minimum alpha filter can be given.
@protocol CIAreaMinimumAlpha <CIAreaReductionFilter>
@end

/// What an area min max filter can be given.
@protocol CIAreaMinMax <CIAreaReductionFilter>
@end

/// What an area min max red filter can be given.
@protocol CIAreaMinMaxRed <CIAreaReductionFilter>
@end

/// What a column average filter can be given.
@protocol CIColumnAverage <CIAreaReductionFilter>
@end

/// What a histogram display filter can be given.
@protocol CIHistogramDisplay <CIFilter>
/// The image to work on.
@property (retain, nonatomic, nullable) CIImage *inputImage;
/// The height, in pixels.
@property (nonatomic) float height;
/// The part above which values are drawn bright.
@property (nonatomic) float highLimit;
/// The part below which values are drawn dark.
@property (nonatomic) float lowLimit;
@end

/// What a k means filter can be given.
@protocol CIKMeans <CIAreaReductionFilter>
/// The colors to start with.
@property (retain, nonatomic, nullable) CIImage *inputMeans;
/// The number of colors to find.
@property (nonatomic) NSInteger count;
/// How many rounds it takes.
@property (nonatomic) float passes;
/// Whether colors are compared as the eye sees them.
@property (nonatomic) bool perceptual;
@end

/// What a row average filter can be given.
@protocol CIRowAverage <CIAreaReductionFilter>
@end

#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// Constructors for the built-in filters by name.
API_AVAILABLE(macos(10.15))
@interface CIFilter(Builtins)
/// A new distance gradient from red mask filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIDistanceGradientFromRedMask> *)distanceGradientFromRedMaskFilter API_AVAILABLE(macos(26.0));
/// A new gaussian gradient filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIGaussianGradient> *)gaussianGradientFilter;
/// A new hue saturation value gradient filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIHueSaturationValueGradient> *)hueSaturationValueGradientFilter;
/// A new linear gradient filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CILinearGradient> *)linearGradientFilter;
/// A new radial gradient filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIRadialGradient> *)radialGradientFilter;
/// A new signed distance gradient from red mask filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISignedDistanceGradientFromRedMask> *)signedDistanceGradientFromRedMaskFilter API_AVAILABLE(macos(26.0));
/// A new smooth linear gradient filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISmoothLinearGradient> *)smoothLinearGradientFilter;
/// A new sharpen luminance filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISharpenLuminance> *)sharpenLuminanceFilter;
/// A new unsharp mask filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIUnsharpMask> *)unsharpMaskFilter;
/// A new circular screen filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICircularScreen> *)circularScreenFilter;
/// A new CMYK halftone filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICMYKHalftone> *)CMYKHalftone;
/// A new dot screen filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIDotScreen> *)dotScreenFilter;
/// A new hatched screen filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIHatchedScreen> *)hatchedScreenFilter;
/// A new line screen filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CILineScreen> *)lineScreenFilter;
/// A new bicubic scale transform filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBicubicScaleTransform> *)bicubicScaleTransformFilter;
/// A new edge preserve upsample filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIEdgePreserveUpsample> *)edgePreserveUpsampleFilter;
/// A new keystone correction combined filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIKeystoneCorrectionCombined> *)keystoneCorrectionCombinedFilter;
/// A new keystone correction horizontal filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIKeystoneCorrectionHorizontal> *)keystoneCorrectionHorizontalFilter;
/// A new keystone correction vertical filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIKeystoneCorrectionVertical> *)keystoneCorrectionVerticalFilter;
/// A new lanczos scale transform filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CILanczosScaleTransform> *)lanczosScaleTransformFilter;
/// A new maximum scale transform filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMaximumScaleTransform> *)maximumScaleTransformFilter API_AVAILABLE(macos(15.0));
/// A new perspective correction filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPerspectiveCorrection> *)perspectiveCorrectionFilter;
/// A new perspective rotate filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPerspectiveRotate> *)perspectiveRotateFilter;
/// A new perspective transform filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPerspectiveTransform> *)perspectiveTransformFilter;
/// A new perspective transform with extent filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPerspectiveTransformWithExtent> *)perspectiveTransformWithExtentFilter;
/// A new straighten filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIStraighten> *)straightenFilter;
/// A new accordion fold transition filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAccordionFoldTransition> *)accordionFoldTransitionFilter;
/// A new bars swipe transition filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBarsSwipeTransition> *)barsSwipeTransitionFilter;
/// A new copy machine transition filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICopyMachineTransition> *)copyMachineTransitionFilter __attribute__((ns_returns_not_retained));
/// A new disintegrate with mask transition filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIDisintegrateWithMaskTransition> *)disintegrateWithMaskTransitionFilter;
/// A new dissolve transition filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIDissolveTransition> *)dissolveTransitionFilter;
/// A new flash transition filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIFlashTransition> *)flashTransitionFilter;
/// A new mod transition filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIModTransition> *)modTransitionFilter;
/// A new page curl transition filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPageCurlTransition> *)pageCurlTransitionFilter;
/// A new page curl with shadow transition filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPageCurlWithShadowTransition> *)pageCurlWithShadowTransitionFilter;
/// A new ripple transition filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIRippleTransition> *)rippleTransitionFilter;
/// A new swipe transition filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISwipeTransition> *)swipeTransitionFilter;
/// A new addition compositing filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)additionCompositingFilter;
/// A new color blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)colorBlendModeFilter;
/// A new color burn blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)colorBurnBlendModeFilter;
/// A new color dodge blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)colorDodgeBlendModeFilter;
/// A new darken blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)darkenBlendModeFilter;
/// A new difference blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)differenceBlendModeFilter;
/// A new divide blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)divideBlendModeFilter;
/// A new exclusion blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)exclusionBlendModeFilter;
/// A new hard light blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)hardLightBlendModeFilter;
/// A new hue blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)hueBlendModeFilter;
/// A new lighten blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)lightenBlendModeFilter;
/// A new linear burn blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)linearBurnBlendModeFilter;
/// A new linear dodge blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)linearDodgeBlendModeFilter;
/// A new linear light blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)linearLightBlendModeFilter API_AVAILABLE(macos(12.0));
/// A new luminosity blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)luminosityBlendModeFilter;
/// A new maximum compositing filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)maximumCompositingFilter;
/// A new minimum compositing filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)minimumCompositingFilter;
/// A new multiply blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)multiplyBlendModeFilter;
/// A new multiply compositing filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)multiplyCompositingFilter;
/// A new overlay blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)overlayBlendModeFilter;
/// A new pin light blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)pinLightBlendModeFilter;
/// A new saturation blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)saturationBlendModeFilter;
/// A new screen blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)screenBlendModeFilter;
/// A new soft light blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)softLightBlendModeFilter;
/// A new source atop compositing filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)sourceAtopCompositingFilter;
/// A new source in compositing filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)sourceInCompositingFilter;
/// A new source out compositing filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)sourceOutCompositingFilter;
/// A new source over compositing filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)sourceOverCompositingFilter;
/// A new subtract blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)subtractBlendModeFilter;
/// A new vivid light blend mode filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICompositeOperation> *)vividLightBlendModeFilter API_AVAILABLE(macos(12.0));
/// A new color absolute difference filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorAbsoluteDifference> *)colorAbsoluteDifferenceFilter API_AVAILABLE(macos(11.0));
/// A new color clamp filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorClamp> *)colorClampFilter;
/// A new color controls filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorControls> *)colorControlsFilter;
/// A new color matrix filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorMatrix> *)colorMatrixFilter;
/// A new color polynomial filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorPolynomial> *)colorPolynomialFilter;
/// A new color threshold filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorThreshold> *)colorThresholdFilter API_AVAILABLE(macos(11.0));
/// A new color threshold otsu filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorThresholdOtsu> *)colorThresholdOtsuFilter API_AVAILABLE(macos(11.0));
/// A new depth to disparity filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIDepthToDisparity> *)depthToDisparityFilter;
/// A new disparity to depth filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIDisparityToDepth> *)disparityToDepthFilter;
/// A new exposure adjust filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIExposureAdjust> *)exposureAdjustFilter;
/// A new gamma adjust filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIGammaAdjust> *)gammaAdjustFilter;
/// A new hue adjust filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIHueAdjust> *)hueAdjustFilter;
/// A new linear to SRGB tone curve filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CILinearToSRGBToneCurve> *)linearToSRGBToneCurveFilter;
/// A new s RGB tone curve to linear filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISRGBToneCurveToLinear> *)sRGBToneCurveToLinearFilter;
/// A new system tone map filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISystemToneMap> *)systemToneMapFilter API_AVAILABLE(macos(26.0));
/// A new temperature and tint filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CITemperatureAndTint> *)temperatureAndTintFilter;
/// A new tone curve filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIToneCurve> *)toneCurveFilter;
/// A new tone map headroom filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIToneMapHeadroom> *)toneMapHeadroomFilter API_AVAILABLE(macos(15.0));
/// A new vibrance filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIVibrance> *)vibranceFilter;
/// A new white point adjust filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIWhitePointAdjust> *)whitePointAdjustFilter;
/// A new color cross polynomial filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorCrossPolynomial> *)colorCrossPolynomialFilter;
/// A new color cube filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorCube> *)colorCubeFilter;
/// A new color cubes mixed with mask filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorCubesMixedWithMask> *)colorCubesMixedWithMaskFilter;
/// A new color cube with color space filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorCubeWithColorSpace> *)colorCubeWithColorSpaceFilter;
/// A new color curves filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorCurves> *)colorCurvesFilter;
/// A new color invert filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorInvert> *)colorInvertFilter;
/// A new color map filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorMap> *)colorMapFilter;
/// A new color monochrome filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorMonochrome> *)colorMonochromeFilter;
/// A new color posterize filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColorPosterize> *)colorPosterizeFilter;
/// A new convert lab to RGB filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIConvertLab> *)convertLabToRGBFilter API_AVAILABLE(macos(13.0));
/// A new convert RG bto lab filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIConvertLab> *)convertRGBtoLabFilter API_AVAILABLE(macos(13.0));
/// A new dither filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIDither> *)ditherFilter;
/// A new document enhancer filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIDocumentEnhancer> *)documentEnhancerFilter;
/// A new false color filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIFalseColor> *)falseColorFilter;
/// A new filter for the difference of two images' colors, or nil if it isn't implemented.
+ (nonnull CIFilter<CILabDeltaE> *)LabDeltaE;
/// A new mask to alpha filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMaskToAlpha> *)maskToAlphaFilter;
/// A new maximum component filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMaximumComponent> *)maximumComponentFilter;
/// A new minimum component filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMinimumComponent> *)minimumComponentFilter;
/// A new palette centroid filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPaletteCentroid> *)paletteCentroidFilter;
/// A new palettize filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPalettize> *)palettizeFilter;
/// A new photo effect chrome filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPhotoEffect> *)photoEffectChromeFilter;
/// A new photo effect fade filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPhotoEffect> *)photoEffectFadeFilter;
/// A new photo effect instant filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPhotoEffect> *)photoEffectInstantFilter;
/// A new photo effect mono filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPhotoEffect> *)photoEffectMonoFilter;
/// A new photo effect noir filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPhotoEffect> *)photoEffectNoirFilter;
/// A new photo effect process filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPhotoEffect> *)photoEffectProcessFilter;
/// A new photo effect tonal filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPhotoEffect> *)photoEffectTonalFilter;
/// A new photo effect transfer filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPhotoEffect> *)photoEffectTransferFilter;
/// A new sepia tone filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISepiaTone> *)sepiaToneFilter;
/// A new thermal filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIThermal> *)thermalFilter;
/// A new vignette filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIVignette> *)vignetteFilter;
/// A new vignette effect filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIVignetteEffect> *)vignetteEffectFilter;
/// A new x ray filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIXRay> *)xRayFilter;
/// A new bump distortion filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBumpDistortion> *)bumpDistortionFilter API_AVAILABLE(macos(11.0));
/// A new bump distortion linear filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBumpDistortionLinear> *)bumpDistortionLinearFilter API_AVAILABLE(macos(11.0));
/// A new circle splash distortion filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICircleSplashDistortion> *)circleSplashDistortionFilter API_AVAILABLE(macos(11.0));
/// A new circular wrap filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICircularWrap> *)circularWrapFilter API_AVAILABLE(macos(11.0));
/// A new displacement distortion filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIDisplacementDistortion> *)displacementDistortionFilter API_AVAILABLE(macos(11.0));
/// A new droste filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIDroste> *)drosteFilter API_AVAILABLE(macos(11.0));
/// A new glass distortion filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIGlassDistortion> *)glassDistortionFilter API_AVAILABLE(macos(11.0));
/// A new glass lozenge filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIGlassLozenge> *)glassLozengeFilter API_AVAILABLE(macos(11.0));
/// A new hole distortion filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIHoleDistortion> *)holeDistortionFilter API_AVAILABLE(macos(11.0));
/// A new light tunnel filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CILightTunnel> *)lightTunnelFilter API_AVAILABLE(macos(11.0));
/// A new nine part stretched filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CINinePartStretched> *)ninePartStretchedFilter API_AVAILABLE(macos(11.0));
/// A new nine part tiled filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CINinePartTiled> *)ninePartTiledFilter API_AVAILABLE(macos(11.0));
/// A new pinch distortion filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPinchDistortion> *)pinchDistortionFilter API_AVAILABLE(macos(11.0));
/// A new stretch crop filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIStretchCrop> *)stretchCropFilter API_AVAILABLE(macos(11.0));
/// A new torus lens distortion filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CITorusLensDistortion> *)torusLensDistortionFilter API_AVAILABLE(macos(11.0));
/// A new twirl distortion filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CITwirlDistortion> *)twirlDistortionFilter API_AVAILABLE(macos(11.0));
/// A new vortex distortion filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIVortexDistortion> *)vortexDistortionFilter API_AVAILABLE(macos(11.0));
/// A new affine clamp filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAffineClamp> *)affineClampFilter;
/// A new affine tile filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAffineTile> *)affineTileFilter;
/// A new eightfold reflected tile filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIEightfoldReflectedTile> *)eightfoldReflectedTileFilter;
/// A new fourfold reflected tile filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIFourfoldReflectedTile> *)fourfoldReflectedTileFilter;
/// A new fourfold rotated tile filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIFourfoldRotatedTile> *)fourfoldRotatedTileFilter;
/// A new fourfold translated tile filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIFourfoldTranslatedTile> *)fourfoldTranslatedTileFilter;
/// A new glide reflected tile filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIGlideReflectedTile> *)glideReflectedTileFilter;
/// A new kaleidoscope filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIKaleidoscope> *)kaleidoscopeFilter;
/// A new op tile filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIOpTile> *)opTileFilter;
/// A new parallelogram tile filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIParallelogramTile> *)parallelogramTileFilter;
/// A new perspective tile filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPerspectiveTile> *)perspectiveTileFilter;
/// A new sixfold reflected tile filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISixfoldReflectedTile> *)sixfoldReflectedTileFilter;
/// A new sixfold rotated tile filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISixfoldRotatedTile> *)sixfoldRotatedTileFilter;
/// A new triangle kaleidoscope filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CITriangleKaleidoscope> *)triangleKaleidoscopeFilter;
/// A new triangle tile filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CITriangleTile> *)triangleTileFilter;
/// A new twelvefold reflected tile filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CITwelvefoldReflectedTile> *)twelvefoldReflectedTileFilter;
/// A new attributed text image generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAttributedTextImageGenerator> *)attributedTextImageGeneratorFilter;
/// A new aztec code generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAztecCodeGenerator> *)aztecCodeGeneratorFilter;
/// A new barcode generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBarcodeGenerator> *)barcodeGeneratorFilter;
/// A new blurred rectangle generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBlurredRectangleGenerator> *)blurredRectangleGeneratorFilter API_AVAILABLE(macos(14.0));
/// A new blurred rounded rectangle generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBlurredRoundedRectangleGenerator> *)blurredRoundedRectangleGeneratorFilter API_AVAILABLE(macos(26.0));
/// A new checkerboard generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICheckerboardGenerator> *)checkerboardGeneratorFilter;
/// A new code128 barcode generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICode128BarcodeGenerator> *)code128BarcodeGeneratorFilter;
/// A new lenticular halo generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CILenticularHaloGenerator> *)lenticularHaloGeneratorFilter;
/// A new mesh generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMeshGenerator> *)meshGeneratorFilter;
/// A new PDF417 barcode generator with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPDF417BarcodeGenerator> *)PDF417BarcodeGenerator;
/// A new QR code generator with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIQRCodeGenerator> *)QRCodeGenerator;
/// A new random generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIRandomGenerator> *)randomGeneratorFilter;
/// A new rounded QR code generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIRoundedQRCodeGenerator> *)roundedQRCodeGeneratorFilter API_AVAILABLE(macos(26.0));
/// A new rounded rectangle generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIRoundedRectangleGenerator> *)roundedRectangleGeneratorFilter;
/// A new rounded rectangle stroke generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIRoundedRectangleStrokeGenerator> *)roundedRectangleStrokeGeneratorFilter API_AVAILABLE(macos(14.0));
/// A new star shine generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIStarShineGenerator> *)starShineGeneratorFilter;
/// A new stripes generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIStripesGenerator> *)stripesGeneratorFilter;
/// A new sunbeams generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISunbeamsGenerator> *)sunbeamsGeneratorFilter;
/// A new text image generator filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CITextImageGenerator> *)textImageGeneratorFilter;
/// A new blend with alpha mask filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBlendWithMask> *)blendWithAlphaMaskFilter;
/// A new blend with blue mask filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBlendWithMask> *)blendWithBlueMaskFilter;
/// A new blend with mask filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBlendWithMask> *)blendWithMaskFilter;
/// A new blend with red mask filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBlendWithMask> *)blendWithRedMaskFilter;
/// A new bloom filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBloom> *)bloomFilter;
/// A new canny edge detector filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICannyEdgeDetector> *)cannyEdgeDetectorFilter API_AVAILABLE(macos(14.0));
/// A new comic effect filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIComicEffect> *)comicEffectFilter;
/// A new convolution3 X3 filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIConvolution> *)convolution3X3Filter;
/// A new convolution5 X5 filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIConvolution> *)convolution5X5Filter;
/// A new convolution7 X7 filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIConvolution> *)convolution7X7Filter;
/// A new convolution9 horizontal filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIConvolution> *)convolution9HorizontalFilter;
/// A new convolution9 vertical filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIConvolution> *)convolution9VerticalFilter;
/// A new convolution RGB3 X3 filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIConvolution> *)convolutionRGB3X3Filter API_AVAILABLE(macos(12.0));
/// A new convolution RGB5 X5 filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIConvolution> *)convolutionRGB5X5Filter API_AVAILABLE(macos(12.0));
/// A new convolution RGB7 X7 filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIConvolution> *)convolutionRGB7X7Filter API_AVAILABLE(macos(12.0));
/// A new convolution RGB9 horizontal filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIConvolution> *)convolutionRGB9HorizontalFilter API_AVAILABLE(macos(12.0));
/// A new convolution RGB9 vertical filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIConvolution> *)convolutionRGB9VerticalFilter API_AVAILABLE(macos(12.0));
/// A new core ML model filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICoreMLModel> *)coreMLModelFilter;
/// A new crystallize filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CICrystallize> *)crystallizeFilter;
/// A new depth of field filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIDepthOfField> *)depthOfFieldFilter;
/// A new edges filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIEdges> *)edgesFilter;
/// A new edge work filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIEdgeWork> *)edgeWorkFilter;
/// A new gabor gradients filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIGaborGradients> *)gaborGradientsFilter;
/// A new gloom filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIGloom> *)gloomFilter;
/// A new height field from mask filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIHeightFieldFromMask> *)heightFieldFromMaskFilter;
/// A new hexagonal pixellate filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIHexagonalPixellate> *)hexagonalPixellateFilter;
/// A new highlight shadow adjust filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIHighlightShadowAdjust> *)highlightShadowAdjustFilter;
/// A new line overlay filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CILineOverlay> *)lineOverlayFilter;
/// A new mix filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMix> *)mixFilter;
/// A new person segmentation filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPersonSegmentation> *)personSegmentationFilter API_AVAILABLE(macos(12.0));
/// A new pixellate filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPixellate> *)pixellateFilter;
/// A new pointillize filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIPointillize> *)pointillizeFilter;
/// A new saliency map filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISaliencyMap> *)saliencyMapFilter;
/// A new shaded material filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIShadedMaterial> *)shadedMaterialFilter;
/// A new sobel gradients filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISobelGradients> *)sobelGradientsFilter API_AVAILABLE(macos(14.0));
/// A new spot color filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISpotColor> *)spotColorFilter;
/// A new spot light filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CISpotLight> *)spotLightFilter;
/// A new bokeh blur filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBokehBlur> *)bokehBlurFilter;
/// A new box blur filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIBoxBlur> *)boxBlurFilter;
/// A new disc blur filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIDiscBlur> *)discBlurFilter;
/// A new gaussian blur filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIGaussianBlur> *)gaussianBlurFilter;
/// A new masked variable blur filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMaskedVariableBlur> *)maskedVariableBlurFilter;
/// A new median filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMedian> *)medianFilter;
/// A new morphology gradient filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMorphologyGradient> *)morphologyGradientFilter;
/// A new morphology maximum filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMorphologyMaximum> *)morphologyMaximumFilter;
/// A new morphology minimum filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMorphologyMinimum> *)morphologyMinimumFilter;
/// A new morphology rectangle maximum filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMorphologyRectangleMaximum> *)morphologyRectangleMaximumFilter;
/// A new morphology rectangle minimum filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMorphologyRectangleMinimum> *)morphologyRectangleMinimumFilter;
/// A new motion blur filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIMotionBlur> *)motionBlurFilter;
/// A new noise reduction filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CINoiseReduction> *)noiseReductionFilter;
/// A new zoom blur filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIZoomBlur> *)zoomBlurFilter;
/// A new area alpha weighted histogram filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAreaHistogram> *)areaAlphaWeightedHistogramFilter API_AVAILABLE(macos(15.0));
/// A new area average filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAreaAverage> *)areaAverageFilter API_AVAILABLE(macos(11.0));
/// A new area average maximum red filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAreaAverageMaximumRed> *)areaAverageMaximumRedFilter API_AVAILABLE(macos(26.0));
/// A new area bounds red filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAreaBoundsRed> *)areaBoundsRedFilter API_AVAILABLE(macos(15.0));
/// A new area histogram filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAreaHistogram> *)areaHistogramFilter API_AVAILABLE(macos(11.0));
/// A new area logarithmic histogram filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAreaLogarithmicHistogram> *)areaLogarithmicHistogramFilter API_AVAILABLE(macos(13.0));
/// A new area maximum filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAreaMaximum> *)areaMaximumFilter API_AVAILABLE(macos(11.0));
/// A new area maximum alpha filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAreaMaximumAlpha> *)areaMaximumAlphaFilter API_AVAILABLE(macos(11.0));
/// A new area minimum filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAreaMinimum> *)areaMinimumFilter API_AVAILABLE(macos(11.0));
/// A new area minimum alpha filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAreaMinimumAlpha> *)areaMinimumAlphaFilter API_AVAILABLE(macos(11.0));
/// A new area min max filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAreaMinMax> *)areaMinMaxFilter API_AVAILABLE(macos(11.0));
/// A new area min max red filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIAreaMinMaxRed> *)areaMinMaxRedFilter API_AVAILABLE(macos(11.0));
/// A new column average filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIColumnAverage> *)columnAverageFilter API_AVAILABLE(macos(11.0));
/// A new histogram display filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIHistogramDisplay> *)histogramDisplayFilter API_AVAILABLE(macos(11.0));
/// A new k means filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIKMeans> *)KMeansFilter API_AVAILABLE(macos(11.0));
/// A new row average filter with its defaults, or nil if it isn't implemented.
+ (nonnull CIFilter<CIRowAverage> *)rowAverageFilter API_AVAILABLE(macos(11.0));
@end

#endif

#ifdef __cplusplus
}
#endif
