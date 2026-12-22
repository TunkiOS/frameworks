#pragma once
#include <CoreGraphics/CGAffineTransform.h>
#include <CoreGraphics/CGColorSpace.h>
#include <CoreGraphics/CGImage.h>
#include <CoreGraphics/CGPath.h>
#include <CoreGraphics/CGFont.h>

/// An opaque graphics drawing destination.
typedef struct CF_BRIDGED_TYPE(id) CGContext *CGContextRef;
#include <CoreGraphics/CGColor.h>
#include <CoreGraphics/CGGradient.h>
#include <CoreGraphics/CGShading.h>

/// How a path is filled or stroked.
typedef CF_ENUM(int32_t, CGPathDrawingMode) {
    kCGPathFill,
    kCGPathEOFill,
    kCGPathStroke,
    kCGPathFillStroke,
    kCGPathEOFillStroke
};

/// How glyphs are painted. The clipping modes also keep later drawing inside the glyphs.
typedef CF_ENUM(int32_t, CGTextDrawingMode) {
    kCGTextFill,
    kCGTextStroke,
    kCGTextFillStroke,
    kCGTextInvisible,
    kCGTextFillClip,
    kCGTextStrokeClip,
    kCGTextFillStrokeClip,
    kCGTextClip
};

/// What the bytes of text are: glyphs of the font, or characters of the Mac's first encoding.
typedef CF_ENUM(int32_t, CGTextEncoding) {
    kCGEncodingFontSpecific,
    kCGEncodingMacRoman
} API_DEPRECATED("Core Text draws text", macos(10.0, 10.9), ios(2.0, 7.0));

/// The Core Foundation type identity of a context.
extern CFTypeID CGContextGetTypeID(void) API_AVAILABLE(macos(10.2), ios(2.0));

/// Retains a graphics context.
extern CGContextRef CGContextRetain(CGContextRef c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Releases a graphics context.
extern void CGContextRelease(CGContextRef c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Saves the current drawing state.
extern void CGContextSaveGState(CGContextRef c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Restores the previously saved state.
extern void CGContextRestoreGState(CGContextRef c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the red, green, blue and alpha components of the fill.
extern void CGContextSetRGBFillColor(CGContextRef c, CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the red, green, blue and alpha components of the stroke.
extern void CGContextSetRGBStrokeColor(CGContextRef c, CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha) API_AVAILABLE(macos(10.0), ios(2.0));
/// Selects a device-gray fill color.
extern void CGContextSetGrayFillColor(CGContextRef _Nullable c, CGFloat gray, CGFloat alpha) API_AVAILABLE(macos(10.0), ios(2.0));
/// Selects a device-gray stroke color.
extern void CGContextSetGrayStrokeColor(CGContextRef _Nullable c, CGFloat gray, CGFloat alpha) API_AVAILABLE(macos(10.0), ios(2.0));
/// Selects a device-CMYK fill color.
extern void CGContextSetCMYKFillColor(CGContextRef _Nullable c, CGFloat cyan, CGFloat magenta, CGFloat yellow, CGFloat black, CGFloat alpha) API_AVAILABLE(macos(10.0), ios(2.0));
/// Selects a device-CMYK stroke color.
extern void CGContextSetCMYKStrokeColor(CGContextRef _Nullable c, CGFloat cyan, CGFloat magenta, CGFloat yellow, CGFloat black, CGFloat alpha) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the fill color and space using a color object.
extern void CGContextSetFillColorWithColor(CGContextRef _Nullable c, CGColorRef _Nullable color) API_AVAILABLE(macos(10.3), ios(2.0));
/// Sets the stroke color and space using a color object.
extern void CGContextSetStrokeColorWithColor(CGContextRef _Nullable c, CGColorRef _Nullable color) API_AVAILABLE(macos(10.3), ios(2.0));
/// Selects a fill color space and resets the color.
extern void CGContextSetFillColorSpace(CGContextRef _Nullable c, CGColorSpaceRef _Nullable space) API_AVAILABLE(macos(10.0), ios(2.0));
/// Selects a stroke color space and resets the color.
extern void CGContextSetStrokeColorSpace(CGContextRef _Nullable c, CGColorSpaceRef _Nullable space) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets fill components in the current fill space.
extern void CGContextSetFillColor(CGContextRef _Nullable c, const CGFloat * _Nullable components) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets stroke components in the current stroke space.
extern void CGContextSetStrokeColor(CGContextRef _Nullable c, const CGFloat * _Nullable components) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets global opacity.
extern void CGContextSetAlpha(CGContextRef c, CGFloat alpha) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the stroke width.
extern void CGContextSetLineWidth(CGContextRef c, CGFloat width) API_AVAILABLE(macos(10.0), ios(2.0));
/// Controls drawing antialiasing.
extern void CGContextSetShouldAntialias(CGContextRef c, bool shouldAntialias) API_AVAILABLE(macos(10.0), ios(2.0));
/// Paints a rectangle using the current fill.
extern void CGContextFillRect(CGContextRef c, CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Paints a rectangle using the current stroke.
extern void CGContextStrokeRect(CGContextRef c, CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Clears the rectangle to transparent.
extern void CGContextClearRect(CGContextRef c, CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the current transformation matrix.
extern CGAffineTransform CGContextGetCTM(CGContextRef c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Appends the specified transformation.
extern void CGContextConcatCTM(CGContextRef c, CGAffineTransform transform) API_AVAILABLE(macos(10.0), ios(2.0));
/// Translates subsequent drawing.
extern void CGContextTranslateCTM(CGContextRef c, CGFloat tx, CGFloat ty) API_AVAILABLE(macos(10.0), ios(2.0));
/// Scales subsequent drawing.
extern void CGContextScaleCTM(CGContextRef c, CGFloat sx, CGFloat sy) API_AVAILABLE(macos(10.0), ios(2.0));
/// Rotates subsequent drawing.
extern void CGContextRotateCTM(CGContextRef c, CGFloat angle) API_AVAILABLE(macos(10.0), ios(2.0));
/// Starts an empty path.
extern void CGContextBeginPath(CGContextRef c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Closes the current subpath.
extern void CGContextClosePath(CGContextRef c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Starts a subpath at the point.
extern void CGContextMoveToPoint(CGContextRef c, CGFloat x, CGFloat y) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds a straight line from the current point.
extern void CGContextAddLineToPoint(CGContextRef c, CGFloat x, CGFloat y) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds a cubic Bézier curve.
extern void CGContextAddCurveToPoint(CGContextRef c, CGFloat cp1x, CGFloat cp1y, CGFloat cp2x, CGFloat cp2y, CGFloat x, CGFloat y) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds a quadratic Bézier curve.
extern void CGContextAddQuadCurveToPoint(CGContextRef c, CGFloat cpx, CGFloat cpy, CGFloat x, CGFloat y) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds the outline of a rectangle.
extern void CGContextAddRect(CGContextRef c, CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds the outline of an ellipse.
extern void CGContextAddEllipseInRect(CGContextRef c, CGRect rect) API_AVAILABLE(macos(10.4), ios(2.0));
/// Fills the current path using nonzero winding.
extern void CGContextFillPath(CGContextRef c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Fills the current path using even-odd winding.
extern void CGContextEOFillPath(CGContextRef c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Strokes the current path.
extern void CGContextStrokePath(CGContextRef c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Restricts the clip to the current path.
extern void CGContextClip(CGContextRef c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Restricts the clip to a rectangle.
extern void CGContextClipToRect(CGContextRef c, CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the bounding box of the clip in user coordinates.
extern CGRect CGContextGetClipBoundingBox(CGContextRef c) API_AVAILABLE(macos(10.3), ios(2.0));
/// Paints an image within a rectangle.
extern void CGContextDrawImage(CGContextRef c, CGRect rect, CGImageRef image) API_AVAILABLE(macos(10.0), ios(2.0));

/// Adds a collection of rectangles.
extern void CGContextAddRects(CGContextRef _Nullable c, const CGRect * _Nullable rects, size_t count) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds connected points.
extern void CGContextAddLines(CGContextRef _Nullable c, const CGPoint * _Nullable points, size_t count) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds an arc around a center.
extern void CGContextAddArc(CGContextRef _Nullable c, CGFloat x, CGFloat y, CGFloat radius, CGFloat startAngle, CGFloat endAngle, int clockwise) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds an arc tangent to two line segments.
extern void CGContextAddArcToPoint(CGContextRef _Nullable c, CGFloat x1, CGFloat y1, CGFloat x2, CGFloat y2, CGFloat radius) API_AVAILABLE(macos(10.0), ios(2.0));
/// Appends a path in the current user coordinate system.
extern void CGContextAddPath(CGContextRef _Nullable c, CGPathRef _Nullable path) API_AVAILABLE(macos(10.2), ios(2.0));
/// Reports whether a path has been started.
extern bool CGContextIsPathEmpty(CGContextRef _Nullable c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the current point in user space.
extern CGPoint CGContextGetPathCurrentPoint(CGContextRef _Nullable c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the bounds of path elements and control points.
extern CGRect CGContextGetPathBoundingBox(CGContextRef _Nullable c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Makes an immutable copy of the current path.
extern CGPathRef _Nullable CGContextCopyPath(CGContextRef _Nullable c) API_AVAILABLE(macos(10.2), ios(2.0));
/// Tests whether a point lies in the region painted by a path.
extern bool CGContextPathContainsPoint(CGContextRef _Nullable c, CGPoint point, CGPathDrawingMode mode) API_AVAILABLE(macos(10.4), ios(2.0));
/// Paints the current path and clears it.
extern void CGContextDrawPath(CGContextRef _Nullable c, CGPathDrawingMode mode) API_AVAILABLE(macos(10.0), ios(2.0));
/// Clips to the even-odd interior of the current path.
extern void CGContextEOClip(CGContextRef _Nullable c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Replaces the path with the outline of its stroked area.
extern void CGContextReplacePathWithStrokedPath(CGContextRef _Nullable c) API_AVAILABLE(macos(10.4), ios(2.0));


/// Paints a linear gradient along the specified axis.
extern void CGContextDrawLinearGradient(CGContextRef _Nullable context, CGGradientRef _Nullable gradient,
    CGPoint startPoint, CGPoint endPoint, CGGradientDrawingOptions options) API_AVAILABLE(macos(10.5), ios(2.0));

/// Paints a radial gradient varying between the specified circles.
extern void CGContextDrawRadialGradient(CGContextRef _Nullable context, CGGradientRef _Nullable gradient,
    CGPoint startCenter, CGFloat startRadius, CGPoint endCenter, CGFloat endRadius, CGGradientDrawingOptions options)
    API_AVAILABLE(macos(10.5), ios(2.0));

/// Paints a caller-defined shading.
extern void CGContextDrawShading(CGContextRef _Nullable context, CGShadingRef _Nullable shading)
    API_AVAILABLE(macos(10.2), ios(2.0));

/// Sets the room added after each glyph.
extern void CGContextSetCharacterSpacing(CGContextRef _Nullable c, CGFloat spacing) API_AVAILABLE(macos(10.0), ios(2.0));
/// Moves where the next text goes.
extern void CGContextSetTextPosition(CGContextRef _Nullable c, CGFloat x, CGFloat y) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns where the next text goes.
extern CGPoint CGContextGetTextPosition(CGContextRef _Nullable c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the matrix that turns text space into user space, with the text position in it.
extern void CGContextSetTextMatrix(CGContextRef _Nullable c, CGAffineTransform t) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the text matrix.
extern CGAffineTransform CGContextGetTextMatrix(CGContextRef _Nullable c) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets how glyphs are painted.
extern void CGContextSetTextDrawingMode(CGContextRef _Nullable c, CGTextDrawingMode mode) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the font glyphs are drawn in.
extern void CGContextSetFont(CGContextRef _Nullable c, CGFontRef _Nullable font) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the size glyphs are drawn at.
extern void CGContextSetFontSize(CGContextRef _Nullable c, CGFloat size) API_AVAILABLE(macos(10.0), ios(2.0));
/// Draws glyphs, each at a place in text space.
extern void CGContextShowGlyphsAtPositions(CGContextRef _Nullable c, const CGGlyph * _Nullable glyphs, const CGPoint * _Nullable Lpositions, size_t count) API_AVAILABLE(macos(10.5), ios(2.0));
/// Asks for smoothed fonts.
extern void CGContextSetShouldSmoothFonts(CGContextRef _Nullable c, bool shouldSmoothFonts) API_AVAILABLE(macos(10.2), ios(2.0));
/// Lets fonts be smoothed.
extern void CGContextSetAllowsFontSmoothing(CGContextRef _Nullable c, bool allowsFontSmoothing) API_AVAILABLE(macos(10.2), ios(2.0));
/// Asks for glyphs between pixels.
extern void CGContextSetShouldSubpixelPositionFonts(CGContextRef _Nullable c, bool shouldSubpixelPositionFonts) API_AVAILABLE(macos(10.5), ios(2.0));
/// Lets glyphs be between pixels.
extern void CGContextSetAllowsFontSubpixelPositioning(CGContextRef _Nullable c, bool allowsFontSubpixelPositioning) API_AVAILABLE(macos(10.5), ios(2.0));
/// Asks for glyphs at the nearest parts of pixels.
extern void CGContextSetShouldSubpixelQuantizeFonts(CGContextRef _Nullable c, bool shouldSubpixelQuantizeFonts) API_AVAILABLE(macos(10.5), ios(2.0));
/// Lets glyphs be at the nearest parts of pixels.
extern void CGContextSetAllowsFontSubpixelQuantization(CGContextRef _Nullable c, bool allowsFontSubpixelQuantization) API_AVAILABLE(macos(10.5), ios(2.0));
/// Sets the font of text by name, its size and what its bytes are.
extern void CGContextSelectFont(CGContextRef _Nullable c, const char * _Nullable name, CGFloat size, CGTextEncoding textEncoding) API_DEPRECATED("Core Text draws text", macos(10.0, 10.9), ios(2.0, 7.0));
/// Draws text at the text position.
extern void CGContextShowText(CGContextRef _Nullable c, const char * _Nullable string, size_t length) API_DEPRECATED("Core Text draws text", macos(10.0, 10.9), ios(2.0, 7.0));
/// Draws text at a place.
extern void CGContextShowTextAtPoint(CGContextRef _Nullable c, CGFloat x, CGFloat y, const char * _Nullable string, size_t length) API_DEPRECATED("Core Text draws text", macos(10.0, 10.9), ios(2.0, 7.0));
/// Draws glyphs at the text position.
extern void CGContextShowGlyphs(CGContextRef _Nullable c, const CGGlyph * _Nullable g, size_t count) API_DEPRECATED("Core Text draws text", macos(10.0, 10.9), ios(2.0, 7.0));
/// Draws glyphs at a place.
extern void CGContextShowGlyphsAtPoint(CGContextRef _Nullable c, CGFloat x, CGFloat y, const CGGlyph * _Nullable glyphs, size_t count) API_DEPRECATED("Core Text draws text", macos(10.0, 10.9), ios(2.0, 7.0));
/// Draws glyphs, each as far from the last as is given.
extern void CGContextShowGlyphsWithAdvances(CGContextRef _Nullable c, const CGGlyph * _Nullable glyphs, const CGSize * _Nullable advances, size_t count) API_DEPRECATED("Core Text draws text", macos(10.0, 10.9), ios(2.0, 7.0));
