/// CTFrame: lines of text set in a shape.
#ifndef __CTFRAME__
#define __CTFRAME__
#include <CoreText/CTDefines.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/// A reference to a frame.
typedef const struct CF_BRIDGED_TYPE(id) __CTFrame *CTFrameRef;

/// The Core Foundation type of frames.
CT_EXPORT CFTypeID CTFrameGetTypeID(void) CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Values for frame progression.
typedef CF_ENUM(uint32_t, CTFrameProgression) {
    /// Frame progression top to bottom.
    kCTFrameProgressionTopToBottom = 0,
    /// Frame progression right to left.
    kCTFrameProgressionRightToLeft = 1,
    /// Frame progression left to right.
    kCTFrameProgressionLeftToRight = 2
};

/// The attribute for frame progression.
CT_EXPORT const CFStringRef kCTFrameProgressionAttributeName
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Values for frame path fill rule.
typedef CF_ENUM(uint32_t, CTFramePathFillRule) {
    /// Frame path fill even odd.
    kCTFramePathFillEvenOdd = 0,
    /// Frame path fill winding number.
    kCTFramePathFillWindingNumber = 1
};

/// The attribute for frame path fill rule.
CT_EXPORT const CFStringRef kCTFramePathFillRuleAttributeName
    CT_AVAILABLE(macos(10.7), ios(4.2), watchos(2.0), tvos(9.0));

/// The attribute for frame path width.
CT_EXPORT const CFStringRef kCTFramePathWidthAttributeName
    CT_AVAILABLE(macos(10.7), ios(4.2), watchos(2.0), tvos(9.0));

/// The attribute for frame clipping paths.
CT_EXPORT const CFStringRef kCTFrameClippingPathsAttributeName
    CT_AVAILABLE(macos(10.7), ios(4.3), watchos(2.0), tvos(9.0));

/// The attribute for frame path clipping path.
CT_EXPORT const CFStringRef kCTFramePathClippingPathAttributeName
    CT_AVAILABLE(macos(10.7), ios(4.3), watchos(2.0), tvos(9.0));

/// The characters the frame was asked to hold.
CT_EXPORT CFRange CTFrameGetStringRange(CTFrameRef frame)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The characters that fit in the frame.
CT_EXPORT CFRange CTFrameGetVisibleStringRange(CTFrameRef frame)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The path the frame fills.
CT_EXPORT CGPathRef CTFrameGetPath(CTFrameRef frame)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The attributes the frame was made with.
CT_EXPORT CFDictionaryRef _Nullable CTFrameGetFrameAttributes(CTFrameRef frame)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The frame's lines, first to last.
CT_EXPORT CFArrayRef CTFrameGetLines(CTFrameRef frame)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Copies the origins of lines, relative to the box of the frame's path.
CT_EXPORT void CTFrameGetLineOrigins(CTFrameRef frame, CFRange range, CGPoint origins[_Nonnull])
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Draws the frame's lines.
CT_EXPORT void CTFrameDraw(CTFrameRef frame, CGContextRef context)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
