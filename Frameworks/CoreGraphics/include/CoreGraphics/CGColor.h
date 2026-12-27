#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreFoundation/CFBase.h>
#include <CoreGraphics/CGColorSpace.h>

/// An immutable color specified in a color space.
typedef struct CF_BRIDGED_TYPE(id) CGColor *CGColorRef;
#include <CoreGraphics/CGPattern.h>

CF_IMPLICIT_BRIDGING_ENABLED

/// Constructs a color from the space's components and alpha.
CG_EXTERN CGColorRef _Nullable CGColorCreate(CGColorSpaceRef _Nonnull space, const CGFloat * _Nonnull components)
    CF_SWIFT_NAME(CGColor.init(colorSpace:components:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Constructs a color in generic grayscale.
CG_EXTERN CGColorRef _Nonnull CGColorCreateGenericGray(CGFloat gray, CGFloat alpha)
    CF_SWIFT_NAME(CGColor.init(gray:alpha:)) API_AVAILABLE(macos(10.5), ios(13.0));
/// Constructs a color in generic RGB.
CG_EXTERN CGColorRef _Nonnull CGColorCreateGenericRGB(CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha)
    CF_SWIFT_NAME(CGColor.init(red:green:blue:alpha:)) API_AVAILABLE(macos(10.5), ios(13.0));
/// Constructs a color in generic CMYK.
CG_EXTERN CGColorRef _Nonnull CGColorCreateGenericCMYK(CGFloat cyan, CGFloat magenta, CGFloat yellow, CGFloat black, CGFloat alpha)
    CF_SWIFT_NAME(CGColor.init(genericCMYKCyan:magenta:yellow:black:alpha:)) API_AVAILABLE(macos(10.5), ios(13.0));
/// Constructs a color in gamma 2.2 grayscale.
CG_EXTERN CGColorRef _Nonnull CGColorCreateGenericGrayGamma2_2(CGFloat gray, CGFloat alpha)
    CF_SWIFT_NAME(CGColor.init(genericGrayGamma2_2Gray:alpha:)) API_AVAILABLE(macos(10.15), ios(13.0));
/// Constructs an sRGB color.
CG_EXTERN CGColorRef _Nonnull CGColorCreateSRGB(CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha)
    CF_SWIFT_NAME(CGColor.init(srgbRed:green:blue:alpha:)) API_AVAILABLE(macos(10.15), ios(13.0));
/// Creates a color with the requested HDR content range.
CG_EXTERN CGColorRef _Nullable CGColorCreateWithContentHeadroom(float headroom, CGColorSpaceRef _Nonnull space, CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha)
    CF_SWIFT_NAME(CGColor.init(headroom:colorSpace:red:green:blue:alpha:)) API_AVAILABLE(macos(26.0), ios(26.0));
/// Returns the content range with respect to reference white.
CG_EXTERN float CGColorGetContentHeadroom(CGColorRef _Nullable color)
    CF_SWIFT_NAME(getter:CGColor.contentHeadroom(self:)) API_AVAILABLE(macos(26.0), ios(26.0));
/// Returns a borrowed, named constant color.
CG_EXTERN CGColorRef _Nullable CGColorGetConstantColor(CFStringRef _Nullable colorName)
    CF_SWIFT_NAME(CGColor.__constantColor(for:)) API_AVAILABLE(macos(10.5), ios(14.0));
/// Forms a color from a retained drawing pattern and its components.
CG_EXTERN CGColorRef _Nullable CGColorCreateWithPattern(CGColorSpaceRef _Nonnull space, CGPatternRef _Nonnull pattern, const CGFloat * _Nonnull components)
    CF_SWIFT_NAME(CGColor.init(patternSpace:pattern:components:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns an owned copy of an immutable color.
CG_EXTERN CGColorRef _Nullable CGColorCreateCopy(CGColorRef _Nullable color)
    CF_SWIFT_NAME(CGColor.copy(self:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Makes a copy with the requested opacity.
CG_EXTERN CGColorRef _Nullable CGColorCreateCopyWithAlpha(CGColorRef _Nullable color, CGFloat alpha)
    CF_SWIFT_NAME(CGColor.copy(self:alpha:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Matches the color to a destination space.
CG_EXTERN CGColorRef _Nullable CGColorCreateCopyByMatchingToColorSpace(CGColorSpaceRef _Nonnull space, CGColorRenderingIntent intent, CGColorRef _Nullable color, CFDictionaryRef _Nullable options)
    CF_SWIFT_NAME(CGColor.converted(to:intent:self:options:)) API_AVAILABLE(macos(10.11), ios(9.0));
/// Retains a color.
CG_EXTERN CGColorRef _Nullable CGColorRetain(CGColorRef _Nullable color)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.3), ios(2.0));
/// Releases a color.
CG_EXTERN void CGColorRelease(CGColorRef _Nullable color)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.3), ios(2.0));
/// Tests color equality.
CG_EXTERN bool CGColorEqualToColor(CGColorRef _Nullable color1, CGColorRef _Nullable color2)
    CF_SWIFT_NAME(CGColor.__equalTo(self:_:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns the number of color components including alpha.
CG_EXTERN size_t CGColorGetNumberOfComponents(CGColorRef _Nullable color)
    CF_SWIFT_NAME(getter:CGColor.numberOfComponents(self:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns borrowed color components including alpha.
CG_EXTERN const CGFloat * _Nullable CGColorGetComponents(CGColorRef _Nullable color)
    CF_SWIFT_NAME(getter:CGColor.__unsafeComponents(self:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns alpha.
CG_EXTERN CGFloat CGColorGetAlpha(CGColorRef _Nullable color)
    CF_SWIFT_NAME(getter:CGColor.alpha(self:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns the color's borrowed color space.
CG_EXTERN CGColorSpaceRef _Nullable CGColorGetColorSpace(CGColorRef _Nullable color)
    CF_SWIFT_NAME(getter:CGColor.colorSpace(self:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns a color's borrowed drawing pattern.
CG_EXTERN CGPatternRef _Nullable CGColorGetPattern(CGColorRef _Nullable color)
    CF_SWIFT_NAME(getter:CGColor.pattern(self:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns the Core Foundation color type identity.
CG_EXTERN CFTypeID CGColorGetTypeID(void)
    CF_SWIFT_NAME(getter:CGColor.typeID()) API_AVAILABLE(macos(10.3), ios(2.0));
/// Name of the opaque white constant.
CG_EXTERN const CFStringRef _Nonnull kCGColorWhite
    CF_SWIFT_NAME(CGColor.__whiteColorName) API_AVAILABLE(macos(10.5), ios(14.0));
/// Name of the opaque black constant.
CG_EXTERN const CFStringRef _Nonnull kCGColorBlack
    CF_SWIFT_NAME(CGColor.__blackColorName) API_AVAILABLE(macos(10.5), ios(14.0));
/// Name of the transparent constant.
CG_EXTERN const CFStringRef _Nonnull kCGColorClear
    CF_SWIFT_NAME(CGColor.__clearColorName) API_AVAILABLE(macos(10.5), ios(14.0));

CF_IMPLICIT_BRIDGING_DISABLED
