#import <Foundation/Foundation.h>
#import <CoreImage/CoreImageDefines.h>
#import <CoreImage/CIFilterConstructor.h>

NS_ASSUME_NONNULL_BEGIN

/// Option of `-apply:arguments:options:`: the color space the result is in.
extern NSString * const kCIApplyOptionColorSpace;
/// Option of `-apply:arguments:options:`: the shape of the area the result defines.
extern NSString * const kCIApplyOptionDefinition;
/// Option of `-apply:arguments:options:`: the rectangle the result covers.
extern NSString * const kCIApplyOptionExtent;
/// Option of `-apply:arguments:options:`: an object passed on to the kernel.
extern NSString * const kCIApplyOptionUserInfo;
/// In an input's attributes, the name of the class of its value.
extern NSString * const kCIAttributeClass;
/// In an input's attributes, the value it has after `-setDefaults`.
extern NSString * const kCIAttributeDefault;
/// In a filter's or input's attributes, a sentence saying what it does.
extern NSString * const kCIAttributeDescription;
/// In an input's attributes, its name for people.
extern NSString * const kCIAttributeDisplayName;
/// In a filter's attributes, the first macOS release that has it.
extern NSString * const kCIAttributeFilterAvailable_Mac;
/// In a filter's attributes, the first iOS release that has it.
extern NSString * const kCIAttributeFilterAvailable_iOS;
/// In a filter's attributes, the array of categories it belongs to.
extern NSString * const kCIAttributeFilterCategories;
/// In a filter's attributes, its name for people.
extern NSString * const kCIAttributeFilterDisplayName;
/// In a filter's attributes, its name.
extern NSString * const kCIAttributeFilterName;
/// In an input's attributes, the value at which it changes nothing.
extern NSString * const kCIAttributeIdentity;
/// In an input's attributes, the greatest value it accepts.
extern NSString * const kCIAttributeMax;
/// In an input's attributes, the least value it accepts.
extern NSString * const kCIAttributeMin;
/// In an input's attributes, its name.
extern NSString * const kCIAttributeName;
/// In a filter's attributes, the address of its reference documentation.
extern NSString * const kCIAttributeReferenceDocumentation;
/// In an input's attributes, the greatest value a slider should offer.
extern NSString * const kCIAttributeSliderMax;
/// In an input's attributes, the least value a slider should offer.
extern NSString * const kCIAttributeSliderMin;
/// The attribute type of an input that takes .
extern NSString * const kCIAttributeType;
/// The attribute type of an input that takes angle.
extern NSString * const kCIAttributeTypeAngle;
/// The attribute type of an input that takes boolean.
extern NSString * const kCIAttributeTypeBoolean;
/// The attribute type of an input that takes color.
extern NSString * const kCIAttributeTypeColor;
/// The attribute type of an input that takes count.
extern NSString * const kCIAttributeTypeCount;
/// The attribute type of an input that takes distance.
extern NSString * const kCIAttributeTypeDistance;
/// The attribute type of an input that takes gradient.
extern NSString * const kCIAttributeTypeGradient;
/// The attribute type of an input that takes image.
extern NSString * const kCIAttributeTypeImage;
/// The attribute type of an input that takes integer.
extern NSString * const kCIAttributeTypeInteger;
/// The attribute type of an input that takes offset.
extern NSString * const kCIAttributeTypeOffset;
/// The attribute type of an input that takes opaque color.
extern NSString * const kCIAttributeTypeOpaqueColor;
/// The attribute type of an input that takes position.
extern NSString * const kCIAttributeTypePosition;
/// The attribute type of an input that takes position3.
extern NSString * const kCIAttributeTypePosition3;
/// The attribute type of an input that takes rectangle.
extern NSString * const kCIAttributeTypeRectangle;
/// The attribute type of an input that takes scalar.
extern NSString * const kCIAttributeTypeScalar;
/// The attribute type of an input that takes time.
extern NSString * const kCIAttributeTypeTime;
/// The attribute type of an input that takes transform.
extern NSString * const kCIAttributeTypeTransform;
/// The category of blur filters.
extern NSString * const kCICategoryBlur;
/// The category of built in filters.
extern NSString * const kCICategoryBuiltIn;
/// The category of color adjustment filters.
extern NSString * const kCICategoryColorAdjustment;
/// The category of color effect filters.
extern NSString * const kCICategoryColorEffect;
/// The category of composite operation filters.
extern NSString * const kCICategoryCompositeOperation;
/// The category of distortion effect filters.
extern NSString * const kCICategoryDistortionEffect;
/// The category of filter generator filters.
extern NSString * const kCICategoryFilterGenerator;
/// The category of generator filters.
extern NSString * const kCICategoryGenerator;
/// The category of geometry adjustment filters.
extern NSString * const kCICategoryGeometryAdjustment;
/// The category of gradient filters.
extern NSString * const kCICategoryGradient;
/// The category of halftone effect filters.
extern NSString * const kCICategoryHalftoneEffect;
/// The category of high dynamic range filters.
extern NSString * const kCICategoryHighDynamicRange;
/// The category of interlaced filters.
extern NSString * const kCICategoryInterlaced;
/// The category of non square pixels filters.
extern NSString * const kCICategoryNonSquarePixels;
/// The category of reduction filters.
extern NSString * const kCICategoryReduction;
/// The category of sharpen filters.
extern NSString * const kCICategorySharpen;
/// The category of still image filters.
extern NSString * const kCICategoryStillImage;
/// The category of stylize filters.
extern NSString * const kCICategoryStylize;
/// The category of tile effect filters.
extern NSString * const kCICategoryTileEffect;
/// The category of transition filters.
extern NSString * const kCICategoryTransition;
/// The category of video filters.
extern NSString * const kCICategoryVideo;
/// High dynamic range, limited to a modest headroom.
extern CIDynamicRangeOption const kCIDynamicRangeConstrainedHigh;
/// The full high dynamic range.
extern CIDynamicRangeOption const kCIDynamicRangeHigh;
/// A dynamic range to render for.
typedef NSString * CIDynamicRangeOption NS_TYPED_ENUM;

/// Standard dynamic range.
extern CIDynamicRangeOption const kCIDynamicRangeStandard;
/// The key of the filter input that takes the amount.
extern NSString * const kCIInputAmountKey;
/// The key of the filter input that takes the angle.
extern NSString * const kCIInputAngleKey;
/// The key of the filter input that takes the aspect ratio.
extern NSString * const kCIInputAspectRatioKey;
/// The key of the filter input that takes the background image.
extern NSString * const kCIInputBackgroundImageKey;
/// The key of the filter input that takes the backside image.
extern NSString * const kCIInputBacksideImageKey;
/// The key of the filter input that takes the bias.
extern NSString * const kCIInputBiasKey;
/// The key of the filter input that takes the bias vector.
extern NSString * const kCIInputBiasVectorKey;
/// The key of the filter input that takes the brightness.
extern NSString * const kCIInputBrightnessKey;
/// The key of the filter input that takes the center.
extern NSString * const kCIInputCenterKey;
/// The key of the filter input that takes the color0.
extern NSString * const kCIInputColor0Key;
/// The key of the filter input that takes the color1.
extern NSString * const kCIInputColor1Key;
/// The key of the filter input that takes the color.
extern NSString * const kCIInputColorKey;
/// The key of the filter input that takes the color space.
extern NSString * const kCIInputColorSpaceKey;
/// The key of the filter input that takes the contrast.
extern NSString * const kCIInputContrastKey;
/// The key of the filter input that takes the count.
extern NSString * const kCIInputCountKey;
/// The key of the filter input that takes the depth image.
extern NSString * const kCIInputDepthImageKey;
/// The key of the filter input that takes the disparity image.
extern NSString * const kCIInputDisparityImageKey;
/// The key of the filter input that takes the ev.
extern NSString * const kCIInputEVKey;
/// The key of the filter input that takes the extent.
extern NSString * const kCIInputExtentKey;
/// The key of the filter input that takes the extrapolate.
extern NSString * const kCIInputExtrapolateKey;
/// The key of the filter input that takes the gradient image.
extern NSString * const kCIInputGradientImageKey;
/// The key of the filter input that takes the image.
extern NSString * const kCIInputImageKey;
/// The key of the filter input that takes the intensity.
extern NSString * const kCIInputIntensityKey;
/// The key of the filter input that takes the mask image.
extern NSString * const kCIInputMaskImageKey;
/// The key of the filter input that takes the matte image.
extern NSString * const kCIInputMatteImageKey;
/// The key of the filter input that takes the palette image.
extern NSString * const kCIInputPaletteImageKey;
/// The key of the filter input that takes the perceptual.
extern NSString * const kCIInputPerceptualKey;
/// The key of the filter input that takes the point0.
extern NSString * const kCIInputPoint0Key;
/// The key of the filter input that takes the point1.
extern NSString * const kCIInputPoint1Key;
/// The key of the filter input that takes the radius0.
extern NSString * const kCIInputRadius0Key;
/// The key of the filter input that takes the radius1.
extern NSString * const kCIInputRadius1Key;
/// The key of the filter input that takes the radius.
extern NSString * const kCIInputRadiusKey;
/// The key of the filter input that takes the refraction.
extern NSString * const kCIInputRefractionKey;
/// The key of the filter input that takes the saturation.
extern NSString * const kCIInputSaturationKey;
/// The key of the filter input that takes the scale.
extern NSString * const kCIInputScaleKey;
/// The key of the filter input that takes the shading image.
extern NSString * const kCIInputShadingImageKey;
/// The key of the filter input that takes the sharpness.
extern NSString * const kCIInputSharpnessKey;
/// The key of the filter input that takes the target image.
extern NSString * const kCIInputTargetImageKey;
/// The key of the filter input that takes the threshold.
extern NSString * const kCIInputThresholdKey;
/// The key of the filter input that takes the time.
extern NSString * const kCIInputTimeKey;
/// The key of the filter input that takes the transform.
extern NSString * const kCIInputTransformKey;
/// The key of the filter input that takes the version.
extern NSString * const kCIInputVersionKey;
/// The key of the filter input that takes the weights.
extern NSString * const kCIInputWeightsKey;
/// The key of the filter input that takes the width.
extern NSString * const kCIInputWidthKey;
/// The key of every filter's output image.
extern NSString * const kCIOutputImageKey;
/// In an input's attributes, the set of controls it belongs to.
extern NSString * const kCIUIParameterSet;
/// The set of controls shown for the fullest use of a filter.
extern NSString * const kCIUISetAdvanced;
/// The set of controls shown for the simplest use of a filter.
extern NSString * const kCIUISetBasic;
/// The set of controls meant for development only.
extern NSString * const kCIUISetDevelopment;
/// The set of controls shown for a closer use of a filter.
extern NSString * const kCIUISetIntermediate;

@class CIKernel, CIImage;
@protocol CIFilterConstructor;

/// A filter: it takes inputs, set by key, and makes an output image. The
/// filters that are built in are made with `+filterWithName:`; they are lazy,
/// so the output image holds a recipe, and nothing is computed until a
/// `CIContext` renders it. A subclass of this class is a custom filter: it
/// implements `-outputImage`, and its inputs are its own properties.
@interface CIFilter : NSObject <NSSecureCoding, NSCopying>

/// The output image: made from the current inputs, nil when a needed input is missing.
@property (readonly, nonatomic, nullable) CIImage *outputImage;
/// The filter's name.
@property (nonatomic, copy) NSString *name;
/// Whether the filter is turned on; it is kept for the program and the output image does not consult it.
@property (getter=isEnabled) BOOL enabled;
/// The keys of the inputs, in order.
@property (nonatomic, readonly) NSArray<NSString *> *inputKeys;
/// The keys of the outputs; `outputImage` for every built-in filter.
@property (nonatomic, readonly) NSArray<NSString *> *outputKeys;
/// Sets every input to its default.
- (void)setDefaults;
/// A dictionary describing the filter (its name, categories and documentation) and, under each input's key, the
/// attributes of that input (its class, type, default and range).
@property (nonatomic, readonly) NSDictionary<NSString *, id> *attributes;
/// Applies a kernel: kernels are not run here, so this gives nil.
- (nullable CIImage *)apply:(CIKernel *)k arguments:(nullable NSArray *)args options:(nullable NSDictionary<NSString *, id> *)dict;

@end

/// What a filter class implements: its output image, and optionally the attributes of its inputs.
NS_SWIFT_NAME(CIFilterProtocol)
@protocol CIFilter

/// The output image.
@property (readonly, nonatomic, nullable) CIImage *outputImage;

@optional
/// Attributes that a custom filter adds to those it is registered with.
+ (nullable NSDictionary<NSString *, id> *)customAttributes;

@end

@interface CIFilter (CIFilterRegistry)

/// Makes the filter with a name, its inputs at their defaults; nil when there is no such filter.
+ (nullable CIFilter *)filterWithName:(NSString *)name;
/// Makes the filter with a name and sets the inputs given as `key, value, ..., nil`. Not for Swift.
+ (nullable CIFilter *)filterWithName:(NSString *)name keysAndValues:key0, ... NS_REQUIRES_NIL_TERMINATION NS_SWIFT_UNAVAILABLE("");
/// Makes the filter with a name and sets the inputs from a dictionary; nil when there is no such filter.
+ (nullable CIFilter *)filterWithName:(NSString *)name withInputParameters:(nullable NSDictionary<NSString *, id> *)params
    NS_SWIFT_NAME(init(name:parameters:));
/// The names of the filters in a category; every filter for nil.
+ (NSArray<NSString *> *)filterNamesInCategory:(nullable NSString *)category;
/// The names of the filters that are in every one of the categories; every filter for nil.
+ (NSArray<NSString *> *)filterNamesInCategories:(nullable NSArray<NSString *> *)categories;
/// Registers a filter: asking for `name` asks the constructor to make it. The attributes name its categories under
/// `kCIAttributeFilterCategories`.
+ (void)registerFilterName:(NSString *)name constructor:(id<CIFilterConstructor>)anObject classAttributes:(NSDictionary<NSString *, id> *)attributes;
/// The name of a filter for people; nil for a name that is not known.
+ (nullable NSString *)localizedNameForFilterName:(NSString *)filterName;
/// The name of a category for people.
+ (NSString *)localizedNameForCategory:(NSString *)category;
/// A sentence saying what a filter does; nil for a name that is not known.
+ (nullable NSString *)localizedDescriptionForFilterName:(NSString *)filterName;
/// The address of a filter's reference documentation; nil for a name that is not known.
+ (nullable NSURL *)localizedReferenceDocumentationForFilterName:(NSString *)filterName;

@end

@interface CIFilter (CIFilterXMPSerialization)

/// XMP data for filters: not made here, so nil.
+ (nullable NSData *)serializedXMPFromFilters:(NSArray<CIFilter *> *)filters inputImageExtent:(CGRect)extent NS_DEPRECATED(10_9, 14_0, 6_0, 17_0);
/// Filters from XMP data: none are read, so the array is empty and the error is set.
+ (NSArray<CIFilter *> *)filterArrayFromSerializedXMP:(NSData *)xmpData inputImageExtent:(CGRect)extent error:(NSError **)outError
    NS_DEPRECATED(10_9, 14_0, 6_0, 17_0);

@end

NS_ASSUME_NONNULL_END
