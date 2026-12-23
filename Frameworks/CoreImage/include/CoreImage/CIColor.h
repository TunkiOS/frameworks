#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CoreImageDefines.h>
#include <Foundation/Foundation.h>
#include <CoreImage/CIVector.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// A color, with its color space.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface CIColor : NSObject <NSSecureCoding, NSCopying> {
@protected
    void *_priv;
    void *_pad[3];
}
/// A new color from a Core Graphics color.
+ (nonnull instancetype)colorWithCGColor:(nonnull CGColorRef)color;
/// A new sRGB color, not multiplied by its alpha.
+ (nonnull instancetype)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha;
/// A new opaque sRGB color.
+ (nonnull instancetype)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue;
/// A new color in a space of three components; nil for any other space.
+ (nullable instancetype)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha colorSpace:(nonnull CGColorSpaceRef)colorSpace API_AVAILABLE(macos(10.12));
/// A new opaque color in a space of three components; nil for any other space.
+ (nullable instancetype)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue colorSpace:(nonnull CGColorSpaceRef)colorSpace API_AVAILABLE(macos(10.12));
/// A new sRGB color from numbers with spaces between them.
+ (nonnull instancetype)colorWithString:(nonnull NSString *)representation;
/// Takes the components and the space of a Core Graphics color.
- (nonnull instancetype)initWithCGColor:(nonnull CGColorRef)color __attribute__((objc_designated_initializer));
/// An sRGB color, not multiplied by its alpha.
- (nonnull instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha;
/// An opaque sRGB color.
- (nonnull instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue API_AVAILABLE(macos(10.11));
/// A color in a space of three components; nil for any other space.
- (nullable instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha colorSpace:(nonnull CGColorSpaceRef)colorSpace API_AVAILABLE(macos(10.12));
/// An opaque color in a space of three components; nil for any other space.
- (nullable instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue colorSpace:(nonnull CGColorSpaceRef)colorSpace API_AVAILABLE(macos(10.12));
/// The number of components, with alpha.
@property (readonly) size_t numberOfComponents;
/// The components, alpha last.
@property (readonly) const CGFloat *components __attribute__((objc_returns_inner_pointer));
/// The alpha.
@property (readonly) CGFloat alpha;
/// The space of the components.
@property (readonly) CGColorSpaceRef colorSpace;
/// The red component.
@property (readonly) CGFloat red;
/// The green component.
@property (readonly) CGFloat green;
/// The blue component.
@property (readonly) CGFloat blue;
/// The components as text, which `colorWithString:` reads.
@property (readonly) NSString * _Nonnull stringRepresentation;
/// Opaque black, in sRGB.
@property (readonly, strong, class) CIColor *blackColor API_AVAILABLE(macos(10.12));
/// Opaque white, in sRGB.
@property (readonly, strong, class) CIColor *whiteColor API_AVAILABLE(macos(10.12));
/// Opaque gray, in sRGB.
@property (readonly, strong, class) CIColor *grayColor API_AVAILABLE(macos(10.12));
/// Opaque red, in sRGB.
@property (readonly, strong, class) CIColor *redColor API_AVAILABLE(macos(10.12));
/// Opaque green, in sRGB.
@property (readonly, strong, class) CIColor *greenColor API_AVAILABLE(macos(10.12));
/// Opaque blue, in sRGB.
@property (readonly, strong, class) CIColor *blueColor API_AVAILABLE(macos(10.12));
/// Opaque cyan, in sRGB.
@property (readonly, strong, class) CIColor *cyanColor API_AVAILABLE(macos(10.12));
/// Opaque magenta, in sRGB.
@property (readonly, strong, class) CIColor *magentaColor API_AVAILABLE(macos(10.12));
/// Opaque yellow, in sRGB.
@property (readonly, strong, class) CIColor *yellowColor API_AVAILABLE(macos(10.12));
/// Black with an alpha of 0, in sRGB.
@property (readonly, strong, class) CIColor *clearColor API_AVAILABLE(macos(10.12));
@end

#endif

#ifdef __cplusplus
}
#endif
