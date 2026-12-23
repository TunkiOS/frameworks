#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#include <CoreImage/CoreImageDefines.h>
#include <CoreImage/CIFilterConstructor.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// The filter's name.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeFilterName;
/// The filter's name for people.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeFilterDisplayName;
/// What it does, for people.
__attribute__((visibility("default"))) extern NSString *const kCIAttributeDescription API_AVAILABLE(macos(10.5));
/// The first macOS that has the filter.
__attribute__((visibility("default"))) extern NSString *const kCIAttributeFilterAvailable_Mac API_AVAILABLE(macos(10.11));
/// The first iOS that has the filter.
__attribute__((visibility("default"))) extern NSString *const kCIAttributeFilterAvailable_iOS API_AVAILABLE(macos(10.11));
/// Where the filter is documented.
__attribute__((visibility("default"))) extern NSString *const kCIAttributeReferenceDocumentation API_AVAILABLE(macos(10.5));
/// The categories the filter is in.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeFilterCategories;
/// The class of an input's value.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeClass;
/// What an input's value stands for.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeType;
/// The least value.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeMin;
/// The greatest value.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeMax;
/// The least value a slider offers.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeSliderMin;
/// The greatest value a slider offers.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeSliderMax;
/// The value it starts with.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeDefault;
/// The value that changes nothing.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeIdentity;
/// The input's name.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeName;
/// The input's name for people.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeDisplayName;
/// Which users an input is for.
__attribute__((visibility("default"))) extern NSString *const kCIUIParameterSet API_AVAILABLE(macos(10.5));
/// For everyone.
__attribute__((visibility("default"))) extern NSString *const kCIUISetBasic API_AVAILABLE(macos(10.5));
/// For users with some practice.
__attribute__((visibility("default"))) extern NSString *const kCIUISetIntermediate API_AVAILABLE(macos(10.5));
/// For users with much practice.
__attribute__((visibility("default"))) extern NSString *const kCIUISetAdvanced API_AVAILABLE(macos(10.5));
/// For those who make filters.
__attribute__((visibility("default"))) extern NSString *const kCIUISetDevelopment API_AVAILABLE(macos(10.5));
/// A time from 0 to 1.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeTypeTime;
/// A number.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeTypeScalar;
/// A distance in pixels.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeTypeDistance;
/// An angle in radians.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeTypeAngle;
/// Yes or no.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeTypeBoolean;
/// A whole number.
__attribute__((visibility("default"))) extern NSString *const kCIAttributeTypeInteger API_AVAILABLE(macos(10.5));
/// A number of things.
__attribute__((visibility("default"))) extern NSString *const kCIAttributeTypeCount API_AVAILABLE(macos(10.5));
/// A point in the image.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeTypePosition;
/// A distance across and up.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeTypeOffset;
/// A point in space.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeTypePosition3;
/// A rectangle.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCIAttributeTypeRectangle;
/// A color without alpha.
__attribute__((visibility("default"))) extern NSString *const kCIAttributeTypeOpaqueColor API_AVAILABLE(macos(10.4));
/// A color.
__attribute__((visibility("default"))) extern NSString *const kCIAttributeTypeColor API_AVAILABLE(macos(10.11));
/// An image of a gradient.
__attribute__((visibility("default"))) extern NSString *const kCIAttributeTypeGradient API_AVAILABLE(macos(10.4));
/// An image.
__attribute__((visibility("default"))) extern NSString *const kCIAttributeTypeImage API_AVAILABLE(macos(10.11));
/// An affine transform.
__attribute__((visibility("default"))) extern NSString *const kCIAttributeTypeTransform API_AVAILABLE(macos(10.11));
/// Filters for distortion effect.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryDistortionEffect;
/// Filters for geometry adjustment.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryGeometryAdjustment;
/// Filters for composite operation.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryCompositeOperation;
/// Filters for halftone effect.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryHalftoneEffect;
/// Filters for color adjustment.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryColorAdjustment;
/// Filters for color effect.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryColorEffect;
/// Filters for transition.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryTransition;
/// Filters for tile effect.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryTileEffect;
/// Filters for generator.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryGenerator;
/// Filters for reduction.
__attribute__((visibility("default"))) extern NSString *const kCICategoryReduction API_AVAILABLE(macos(10.5));
/// Filters for gradient.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryGradient;
/// Filters for stylize.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryStylize;
/// Filters for sharpen.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategorySharpen;
/// Filters for blur.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryBlur;
/// Filters that are quick enough for video.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryVideo;
/// Filters for still images.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryStillImage;
/// Filters for interlaced video.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryInterlaced;
/// Filters for pixels that aren't square.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryNonSquarePixels;
/// Filters for colors brighter than white.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryHighDynamicRange;
/// Filters that come with the framework.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kCICategoryBuiltIn;
/// Filters made of other filters.
__attribute__((visibility("default"))) extern NSString *const kCICategoryFilterGenerator API_AVAILABLE(macos(10.5));
/// The area that a kernel's result covers.
__attribute__((visibility("default"))) extern NSString *const kCIApplyOptionExtent API_AVAILABLE(macos(10.4));
/// The shape that a kernel's result covers.
__attribute__((visibility("default"))) extern NSString *const kCIApplyOptionDefinition API_AVAILABLE(macos(10.4));
/// An object that is passed on.
__attribute__((visibility("default"))) extern NSString *const kCIApplyOptionUserInfo API_AVAILABLE(macos(10.4));
/// The color space a kernel works in.
__attribute__((visibility("default"))) extern NSString *const kCIApplyOptionColorSpace API_AVAILABLE(macos(10.4));
/// The key of a filter's result.
__attribute__((visibility("default"))) extern NSString *const kCIOutputImageKey API_AVAILABLE(macos(10.5));
/// The key of the background image input.
__attribute__((visibility("default"))) extern NSString *const kCIInputBackgroundImageKey API_AVAILABLE(macos(10.5));
/// The key of the image input.
__attribute__((visibility("default"))) extern NSString *const kCIInputImageKey API_AVAILABLE(macos(10.5));
/// The key of the depth image input.
__attribute__((visibility("default"))) extern NSString *const kCIInputDepthImageKey API_AVAILABLE(macos(10.13));
/// The key of the disparity image input.
__attribute__((visibility("default"))) extern NSString *const kCIInputDisparityImageKey API_AVAILABLE(macos(10.13));
/// The key of the amount input.
__attribute__((visibility("default"))) extern NSString *const kCIInputAmountKey API_AVAILABLE(macos(10.14));
/// The key of the count input.
__attribute__((visibility("default"))) extern NSString *const kCIInputCountKey API_AVAILABLE(macos(26.0));
/// The key of the threshold input.
__attribute__((visibility("default"))) extern NSString *const kCIInputThresholdKey API_AVAILABLE(macos(26.0));
/// The key of the time input.
__attribute__((visibility("default"))) extern NSString *const kCIInputTimeKey API_AVAILABLE(macos(10.5));
/// The key of the transform input.
__attribute__((visibility("default"))) extern NSString *const kCIInputTransformKey API_AVAILABLE(macos(10.5));
/// The key of the scale input.
__attribute__((visibility("default"))) extern NSString *const kCIInputScaleKey API_AVAILABLE(macos(10.5));
/// The key of the aspect ratio input.
__attribute__((visibility("default"))) extern NSString *const kCIInputAspectRatioKey API_AVAILABLE(macos(10.5));
/// The key of the center input.
__attribute__((visibility("default"))) extern NSString *const kCIInputCenterKey API_AVAILABLE(macos(10.5));
/// The key of the radius input.
__attribute__((visibility("default"))) extern NSString *const kCIInputRadiusKey API_AVAILABLE(macos(10.5));
/// The key of the radius0 input.
__attribute__((visibility("default"))) extern NSString *const kCIInputRadius0Key API_AVAILABLE(macos(26.0));
/// The key of the radius1 input.
__attribute__((visibility("default"))) extern NSString *const kCIInputRadius1Key API_AVAILABLE(macos(26.0));
/// The key of the angle input.
__attribute__((visibility("default"))) extern NSString *const kCIInputAngleKey API_AVAILABLE(macos(10.5));
/// The key of the refraction input.
__attribute__((visibility("default"))) extern NSString *const kCIInputRefractionKey API_AVAILABLE(macos(10.5));
/// The key of the width input.
__attribute__((visibility("default"))) extern NSString *const kCIInputWidthKey API_AVAILABLE(macos(10.5));
/// The key of the sharpness input.
__attribute__((visibility("default"))) extern NSString *const kCIInputSharpnessKey API_AVAILABLE(macos(10.5));
/// The key of the intensity input.
__attribute__((visibility("default"))) extern NSString *const kCIInputIntensityKey API_AVAILABLE(macos(10.5));
/// The key of the EV input.
__attribute__((visibility("default"))) extern NSString *const kCIInputEVKey API_AVAILABLE(macos(10.5));
/// The key of the saturation input.
__attribute__((visibility("default"))) extern NSString *const kCIInputSaturationKey API_AVAILABLE(macos(10.5));
/// The key of the color input.
__attribute__((visibility("default"))) extern NSString *const kCIInputColorKey API_AVAILABLE(macos(10.5));
/// The key of the color0 input.
__attribute__((visibility("default"))) extern NSString *const kCIInputColor0Key API_AVAILABLE(macos(26.0));
/// The key of the color1 input.
__attribute__((visibility("default"))) extern NSString *const kCIInputColor1Key API_AVAILABLE(macos(26.0));
/// The key of the color space input.
__attribute__((visibility("default"))) extern NSString *const kCIInputColorSpaceKey API_AVAILABLE(macos(26.0));
/// The key of the brightness input.
__attribute__((visibility("default"))) extern NSString *const kCIInputBrightnessKey API_AVAILABLE(macos(10.5));
/// The key of the contrast input.
__attribute__((visibility("default"))) extern NSString *const kCIInputContrastKey API_AVAILABLE(macos(10.5));
/// The key of the extrapolate input.
__attribute__((visibility("default"))) extern NSString *const kCIInputExtrapolateKey API_AVAILABLE(macos(26.0));
/// The key of the perceptual input.
__attribute__((visibility("default"))) extern NSString *const kCIInputPerceptualKey API_AVAILABLE(macos(26.0));
/// The key of the bias input.
__attribute__((visibility("default"))) extern NSString *const kCIInputBiasKey API_AVAILABLE(macos(10.5));
/// The key of the bias vector input.
__attribute__((visibility("default"))) extern NSString *const kCIInputBiasVectorKey API_AVAILABLE(macos(26.0));
/// The key of the weights input.
__attribute__((visibility("default"))) extern NSString *const kCIInputWeightsKey API_AVAILABLE(macos(10.11));
/// The key of the gradient image input.
__attribute__((visibility("default"))) extern NSString *const kCIInputGradientImageKey API_AVAILABLE(macos(10.5));
/// The key of the mask image input.
__attribute__((visibility("default"))) extern NSString *const kCIInputMaskImageKey API_AVAILABLE(macos(10.5));
/// The key of the matte image input.
__attribute__((visibility("default"))) extern NSString *const kCIInputMatteImageKey API_AVAILABLE(macos(10.14));
/// The key of the shading image input.
__attribute__((visibility("default"))) extern NSString *const kCIInputShadingImageKey API_AVAILABLE(macos(10.5));
/// The key of the target image input.
__attribute__((visibility("default"))) extern NSString *const kCIInputTargetImageKey API_AVAILABLE(macos(10.5));
/// The key of the backside image input.
__attribute__((visibility("default"))) extern NSString *const kCIInputBacksideImageKey API_AVAILABLE(macos(26.0));
/// The key of the palette image input.
__attribute__((visibility("default"))) extern NSString *const kCIInputPaletteImageKey API_AVAILABLE(macos(26.0));
/// The key of the extent input.
__attribute__((visibility("default"))) extern NSString *const kCIInputExtentKey API_AVAILABLE(macos(10.5));
/// The key of the point0 input.
__attribute__((visibility("default"))) extern NSString *const kCIInputPoint0Key API_AVAILABLE(macos(26.0));
/// The key of the point1 input.
__attribute__((visibility("default"))) extern NSString *const kCIInputPoint1Key API_AVAILABLE(macos(26.0));
/// The key of the version input.
__attribute__((visibility("default"))) extern NSString *const kCIInputVersionKey API_AVAILABLE(macos(10.11));
/// A range of brightness.
typedef NSString *CIDynamicRangeOption __attribute__((swift_wrapper(enum)));
/// Up to white.
__attribute__((visibility("default"))) extern const CIDynamicRangeOption kCIDynamicRangeStandard API_AVAILABLE(macos(26.0));
/// A little brighter than white.
__attribute__((visibility("default"))) extern const CIDynamicRangeOption kCIDynamicRangeConstrainedHigh API_AVAILABLE(macos(26.0));
/// As bright as it goes.
__attribute__((visibility("default"))) extern const CIDynamicRangeOption kCIDynamicRangeHigh API_AVAILABLE(macos(26.0));
@class CIKernel;
@class CIImage;
@protocol CIFilterConstructor;

/// Makes an image from images and other values, which are its inputs.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface CIFilter : NSObject <NSSecureCoding, NSCopying> {
@protected
    void *_priv[8];
}
/// The result, or nil if an input is missing.
@property (readonly, nonatomic, nullable) CIImage *outputImage API_AVAILABLE(macos(10.10));
/// The filter's name.
@property (copy, nonatomic) NSString * _Nonnull name;
/// Whether it is switched on where it is attached to a layer.
@property (getter=isEnabled) BOOL enabled API_AVAILABLE(macos(10.5));
/// The keys of what it can be given.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull inputKeys;
/// The keys of what it makes.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull outputKeys;
/// Gives the inputs the values they start with.
- (void)setDefaults;
/// What is known about the filter and its inputs.
@property (readonly, nonatomic) NSDictionary<NSString *,id> * _Nonnull attributes;
/// Runs a kernel with arguments and options.
- (nullable CIImage *)apply:(nonnull CIKernel *)k arguments:(nullable NSArray *)args options:(nullable NSDictionary<NSString *,id> *)dict API_AVAILABLE(macos(10.4));
/// Runs a kernel with arguments, and options as keys and values up to nil.
- (nullable CIImage *)apply:(nonnull CIKernel *)k, ... __attribute__((sentinel(0, 1))) API_AVAILABLE(macos(10.4)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
@end

/// Makes an image from images and other values, which are its inputs.
@protocol CIFilter
/// The result, or nil if an input is missing.
@property (readonly, nonatomic, nullable) CIImage *outputImage;
@optional
/// What a filter of one's own tells about itself.
+ (nullable NSDictionary<NSString *,id> *)customAttributes;
@end

/// Finds filters by name.
@interface CIFilter(CIFilterRegistry)
/// A new filter with its defaults; nil for an unknown name.
+ (nullable CIFilter *)filterWithName:(nonnull NSString *)name;
/// A new filter with some inputs set, up to nil.
+ (nullable CIFilter *)filterWithName:(nonnull NSString *)name keysAndValues:(id)key0, ... __attribute__((sentinel(0, 1))) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// A new filter with some inputs set.
+ (nullable CIFilter *)filterWithName:(nonnull NSString *)name withInputParameters:(nullable NSDictionary<NSString *,id> *)params API_AVAILABLE(macos(10.10));
/// The names of the filters in a category; of all for nil.
+ (nonnull NSArray<NSString *> *)filterNamesInCategory:(nullable NSString *)category;
/// The names of the filters that are in all of the categories.
+ (nonnull NSArray<NSString *> *)filterNamesInCategories:(nullable NSArray<NSString *> *)categories;
/// Adds a filter that a constructor makes.
+ (void)registerFilterName:(nonnull NSString *)name constructor:(nonnull id<CIFilterConstructor>)anObject classAttributes:(nonnull NSDictionary<NSString *,id> *)attributes API_AVAILABLE(macos(10.4));
/// A filter's name for people.
+ (nullable NSString *)localizedNameForFilterName:(nonnull NSString *)filterName API_AVAILABLE(macos(10.4));
/// A category's name for people.
+ (nonnull NSString *)localizedNameForCategory:(nonnull NSString *)category API_AVAILABLE(macos(10.4));
/// What a filter does, for people, or nil.
+ (nullable NSString *)localizedDescriptionForFilterName:(nonnull NSString *)filterName API_AVAILABLE(macos(10.4));
/// Where a filter is documented, or nil.
+ (nullable NSURL *)localizedReferenceDocumentationForFilterName:(nonnull NSString *)filterName API_AVAILABLE(macos(10.4));
@end

/// Filters in the metadata of an image. Only some have a form there.
@interface CIFilter(CIFilterXMPSerialization)
/// The metadata for filters, or nil.
+ (nullable NSData *)serializedXMPFromFilters:(nonnull NSArray<CIFilter *> *)filters inputImageExtent:(CGRect)extent API_DEPRECATED("No longer supported.", macos(10.9, 14.0));
/// The filters of metadata, which are none if there is an error.
+ (nonnull NSArray<CIFilter *> *)filterArrayFromSerializedXMP:(nonnull NSData *)xmpData inputImageExtent:(CGRect)extent error:(NSError * _Nullable * _Nullable)outError API_DEPRECATED("No longer supported.", macos(10.9, 14.0));
@end

#endif

#ifdef __cplusplus
}
#endif
