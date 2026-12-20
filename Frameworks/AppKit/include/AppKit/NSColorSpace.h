#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// A color space's component model.
typedef NS_ENUM(NSInteger, NSColorSpaceModel) {
    /// A space whose component model is unknown.
    NSColorSpaceModelUnknown = -1,
    /// A grayscale space.
    NSColorSpaceModelGray = 0,
    /// A red, green and blue space.
    NSColorSpaceModelRGB NS_SWIFT_NAME(rgb) = 1,
    /// A cyan, magenta, yellow and black space.
    NSColorSpaceModelCMYK NS_SWIFT_NAME(cmyk) = 2,
    /// A Lab color space.
    NSColorSpaceModelLAB NS_SWIFT_NAME(lab) = 3,
    /// A space with custom component names.
    NSColorSpaceModelDeviceN = 4,
    /// A color table space.
    NSColorSpaceModelIndexed = 5,
    /// A pattern color space.
    NSColorSpaceModelPatterned = 6,
} NS_SWIFT_NAME(NSColorSpace.Model);

/// Legacy spellings of the model values.
static const NSColorSpaceModel NSUnknownColorSpaceModel API_DEPRECATED("Use NSColorSpaceModel values", macos(10.0, 10.14)) = NSColorSpaceModelUnknown;
/// Grayscale.
static const NSColorSpaceModel NSGrayColorSpaceModel API_DEPRECATED("Use NSColorSpaceModel values", macos(10.0, 10.14)) = NSColorSpaceModelGray;
/// RGB.
static const NSColorSpaceModel NSRGBColorSpaceModel API_DEPRECATED("Use NSColorSpaceModel values", macos(10.0, 10.14)) = NSColorSpaceModelRGB;
/// CMYK.
static const NSColorSpaceModel NSCMYKColorSpaceModel API_DEPRECATED("Use NSColorSpaceModel values", macos(10.0, 10.14)) = NSColorSpaceModelCMYK;
/// Lab.
static const NSColorSpaceModel NSLABColorSpaceModel API_DEPRECATED("Use NSColorSpaceModel values", macos(10.0, 10.14)) = NSColorSpaceModelLAB;
/// DeviceN.
static const NSColorSpaceModel NSDeviceNColorSpaceModel API_DEPRECATED("Use NSColorSpaceModel values", macos(10.0, 10.14)) = NSColorSpaceModelDeviceN;
/// Indexed.
static const NSColorSpaceModel NSIndexedColorSpaceModel API_DEPRECATED("Use NSColorSpaceModel values", macos(10.0, 10.14)) = NSColorSpaceModelIndexed;
/// Patterned.
static const NSColorSpaceModel NSPatternColorSpaceModel API_DEPRECATED("Use NSColorSpaceModel values", macos(10.0, 10.14)) = NSColorSpaceModelPatterned;

/// Defines the interpretation of a color's numerical component values.
NS_SWIFT_SENDABLE
@interface NSColorSpace : NSObject <NSSecureCoding>
/// Creates a space described by an ICC profile.
- (nullable instancetype)initWithICCProfileData:(NSData *)iccData NS_SWIFT_NAME(init(iccProfileData:));
/// Creates a space from a ColorSync profile.
- (nullable instancetype)initWithColorSyncProfile:(void *)profile NS_SWIFT_NAME(init(colorSyncProfile:));
/// Creates a space using a Core Graphics color space.
- (nullable instancetype)initWithCGColorSpace:(CGColorSpaceRef)cgColorSpace NS_SWIFT_NAME(init(cgColorSpace:)) API_AVAILABLE(macos(10.5));
/// Lists available spaces in the requested component model.
+ (NSArray<NSColorSpace *> *)availableColorSpacesWithModel:(NSColorSpaceModel)model NS_SWIFT_NAME(availableColorSpaces(with:)) API_AVAILABLE(macos(10.6));
/// The ICC profile, when available.
@property(strong, readonly, nullable) NSData *ICCProfileData NS_SWIFT_NAME(iccProfileData);
/// The ColorSync profile, when available.
@property(readonly, nullable) void *colorSyncProfile;
/// The corresponding Core Graphics space.
@property(readonly, nullable) CGColorSpaceRef CGColorSpace NS_SWIFT_NAME(cgColorSpace) API_AVAILABLE(macos(10.5));
/// The count of color components, without alpha.
@property(readonly) NSInteger numberOfColorComponents;
/// The model describing the space's components.
@property(readonly) NSColorSpaceModel colorSpaceModel;
/// The localized display name, when available.
@property(copy, readonly, nullable) NSString *localizedName;
/// Standard sRGB.
@property(class, strong, readonly) NSColorSpace *sRGBColorSpace NS_SWIFT_NAME(sRGB) API_AVAILABLE(macos(10.5));
/// Generic grayscale with gamma 2.2.
@property(class, strong, readonly) NSColorSpace *genericGamma22GrayColorSpace NS_SWIFT_NAME(genericGamma22Gray) API_AVAILABLE(macos(10.6));
/// Extended sRGB.
@property(class, strong, readonly) NSColorSpace *extendedSRGBColorSpace NS_SWIFT_NAME(extendedSRGB) API_AVAILABLE(macos(10.12));
/// Extended grayscale with gamma 2.2.
@property(class, strong, readonly) NSColorSpace *extendedGenericGamma22GrayColorSpace NS_SWIFT_NAME(extendedGenericGamma22Gray) API_AVAILABLE(macos(10.12));
/// Display P3.
@property(class, strong, readonly) NSColorSpace *displayP3ColorSpace NS_SWIFT_NAME(displayP3) API_AVAILABLE(macos(10.12));
/// Adobe RGB (1998).
@property(class, strong, readonly) NSColorSpace *adobeRGB1998ColorSpace NS_SWIFT_NAME(adobeRGB1998) API_AVAILABLE(macos(10.5));
/// Generic RGB.
@property(class, strong, readonly) NSColorSpace *genericRGBColorSpace NS_SWIFT_NAME(genericRGB);
/// Generic grayscale.
@property(class, strong, readonly) NSColorSpace *genericGrayColorSpace NS_SWIFT_NAME(genericGray);
/// Generic CMYK.
@property(class, strong, readonly) NSColorSpace *genericCMYKColorSpace NS_SWIFT_NAME(genericCMYK);
/// Device RGB.
@property(class, strong, readonly) NSColorSpace *deviceRGBColorSpace NS_SWIFT_NAME(deviceRGB);
/// Device grayscale.
@property(class, strong, readonly) NSColorSpace *deviceGrayColorSpace NS_SWIFT_NAME(deviceGray);
/// Device CMYK.
@property(class, strong, readonly) NSColorSpace *deviceCMYKColorSpace NS_SWIFT_NAME(deviceCMYK);
@end

NS_ASSUME_NONNULL_END
