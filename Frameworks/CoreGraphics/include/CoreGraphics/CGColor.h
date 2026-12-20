#pragma once
#include <CoreFoundation/CFBase.h>
#include <CoreGraphics/CGColorSpace.h>

/// An immutable color specified in a color space.
typedef struct CF_BRIDGED_TYPE(id) CGColor *CGColorRef;
#include <CoreGraphics/CGPattern.h>

/// Constructs a color from the space's components and alpha.
extern CGColorRef _Nullable CGColorCreate(CGColorSpaceRef _Nullable space, const CGFloat * _Nullable components) API_AVAILABLE(macos(10.3), ios(2.0));
/// Constructs a color in generic grayscale.
extern CGColorRef _Nonnull CGColorCreateGenericGray(CGFloat gray, CGFloat alpha) API_AVAILABLE(macos(10.5), ios(13.0));
/// Constructs a color in generic RGB.
extern CGColorRef _Nonnull CGColorCreateGenericRGB(CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha) API_AVAILABLE(macos(10.5), ios(13.0));
/// Constructs a color in generic CMYK.
extern CGColorRef _Nonnull CGColorCreateGenericCMYK(CGFloat cyan, CGFloat magenta, CGFloat yellow, CGFloat black, CGFloat alpha) API_AVAILABLE(macos(10.5), ios(13.0));
/// Constructs a color in gamma 2.2 grayscale.
extern CGColorRef _Nonnull CGColorCreateGenericGrayGamma2_2(CGFloat gray, CGFloat alpha) API_AVAILABLE(macos(10.15), ios(13.0));
/// Constructs an sRGB color.
extern CGColorRef _Nonnull CGColorCreateSRGB(CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha) API_AVAILABLE(macos(10.15), ios(13.0));
/// Creates a color with the requested HDR content range.
extern CGColorRef _Nullable CGColorCreateWithContentHeadroom(float headroom, CGColorSpaceRef _Nullable space, CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha) API_AVAILABLE(macos(26.0), ios(26.0));
/// Returns the content range with respect to reference white.
extern float CGColorGetContentHeadroom(CGColorRef _Nullable color) API_AVAILABLE(macos(26.0), ios(26.0));
/// Returns a borrowed, named constant color.
extern CGColorRef _Nullable CGColorGetConstantColor(CFStringRef _Nullable colorName) API_AVAILABLE(macos(10.5), ios(14.0));
/// Forms a color from a retained drawing pattern and its components.
extern CGColorRef _Nullable CGColorCreateWithPattern(CGColorSpaceRef _Nullable space, CGPatternRef _Nullable pattern, const CGFloat * _Nullable components) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns an owned copy of an immutable color.
extern CGColorRef _Nullable CGColorCreateCopy(CGColorRef _Nullable color) API_AVAILABLE(macos(10.3), ios(2.0));
/// Makes a copy with the requested opacity.
extern CGColorRef _Nullable CGColorCreateCopyWithAlpha(CGColorRef _Nullable color, CGFloat alpha) API_AVAILABLE(macos(10.3), ios(2.0));
/// Matches the color to a destination space.
extern CGColorRef _Nullable CGColorCreateCopyByMatchingToColorSpace(CGColorSpaceRef _Nullable space, CGColorRenderingIntent intent, CGColorRef _Nullable color, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.11), ios(9.0));
/// Retains a color.
extern CGColorRef _Nullable CGColorRetain(CGColorRef _Nullable color) API_AVAILABLE(macos(10.3), ios(2.0));
/// Releases a color.
extern void CGColorRelease(CGColorRef _Nullable color) API_AVAILABLE(macos(10.3), ios(2.0));
/// Tests color equality.
extern bool CGColorEqualToColor(CGColorRef _Nullable color1, CGColorRef _Nullable color2) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns the number of color components including alpha.
extern size_t CGColorGetNumberOfComponents(CGColorRef _Nullable color) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns borrowed color components including alpha.
extern const CGFloat * _Nullable CGColorGetComponents(CGColorRef _Nullable color) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns alpha.
extern CGFloat CGColorGetAlpha(CGColorRef _Nullable color) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns the color's borrowed color space.
extern CGColorSpaceRef _Nullable CGColorGetColorSpace(CGColorRef _Nullable color) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns a color's borrowed drawing pattern.
extern CGPatternRef _Nullable CGColorGetPattern(CGColorRef _Nullable color) API_AVAILABLE(macos(10.3), ios(2.0));
/// Returns the Core Foundation color type identity.
extern CFTypeID CGColorGetTypeID(void) API_AVAILABLE(macos(10.3), ios(2.0));
/// Name of the opaque white constant.
extern const CFStringRef _Nonnull kCGColorWhite API_AVAILABLE(macos(10.5), ios(14.0));
/// Name of the opaque black constant.
extern const CFStringRef _Nonnull kCGColorBlack API_AVAILABLE(macos(10.5), ios(14.0));
/// Name of the transparent constant.
extern const CFStringRef _Nonnull kCGColorClear API_AVAILABLE(macos(10.5), ios(14.0));
