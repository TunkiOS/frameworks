#pragma once
#include <CoreGraphics/CGBase.h>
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
#include <CoreGraphics/CGPDFDocument.h>
#include <CoreGraphics/CGToneMapping.h>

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

CF_IMPLICIT_BRIDGING_ENABLED

/// How carefully an image drawn at another size is resampled.
typedef CF_ENUM(int32_t, CGInterpolationQuality) {
    kCGInterpolationDefault = 0,
    kCGInterpolationNone = 1,
    kCGInterpolationLow = 2,
    kCGInterpolationMedium = 4,
    kCGInterpolationHigh = 3
};

/// How what is drawn is mixed with what is there.
typedef CF_ENUM(int32_t, CGBlendMode) {
    // The blend modes of PDF.
    kCGBlendModeNormal = 0,
    kCGBlendModeMultiply,
    kCGBlendModeScreen,
    kCGBlendModeOverlay,
    kCGBlendModeDarken,
    kCGBlendModeLighten,
    kCGBlendModeColorDodge,
    kCGBlendModeColorBurn,
    kCGBlendModeSoftLight,
    kCGBlendModeHardLight,
    kCGBlendModeDifference,
    kCGBlendModeExclusion,
    kCGBlendModeHue,
    kCGBlendModeSaturation,
    kCGBlendModeColor,
    kCGBlendModeLuminosity,
    // Porter and Duff's operators.
    kCGBlendModeClear,
    kCGBlendModeCopy,
    kCGBlendModeSourceIn,
    kCGBlendModeSourceOut,
    kCGBlendModeSourceAtop,
    kCGBlendModeDestinationOver,
    kCGBlendModeDestinationIn,
    kCGBlendModeDestinationOut,
    kCGBlendModeDestinationAtop,
    kCGBlendModeXOR CF_SWIFT_NAME(xor),
    // Sums of the two.
    kCGBlendModePlusDarker,
    kCGBlendModePlusLighter
};

/// The Core Foundation type identity of a context.
CG_EXTERN CFTypeID CGContextGetTypeID(void)
    CF_SWIFT_NAME(getter:CGContext.typeID()) API_AVAILABLE(macos(10.2), ios(2.0));

/// Retains a graphics context.
CG_EXTERN CGContextRef _Nullable CGContextRetain(CGContextRef _Nullable c)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));
/// Releases a graphics context.
CG_EXTERN void CGContextRelease(CGContextRef _Nullable c)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));
/// Saves the current drawing state.
CG_EXTERN void CGContextSaveGState(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.saveGState(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Restores the previously saved state.
CG_EXTERN void CGContextRestoreGState(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.restoreGState(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the red, green, blue and alpha components of the fill.
CG_EXTERN void CGContextSetRGBFillColor(CGContextRef _Nullable c, CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha)
    CF_SWIFT_NAME(CGContext.setFillColor(self:red:green:blue:alpha:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the red, green, blue and alpha components of the stroke.
CG_EXTERN void CGContextSetRGBStrokeColor(CGContextRef _Nullable c, CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha)
    CF_SWIFT_NAME(CGContext.setStrokeColor(self:red:green:blue:alpha:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Selects a device-gray fill color.
CG_EXTERN void CGContextSetGrayFillColor(CGContextRef _Nullable c, CGFloat gray, CGFloat alpha)
    CF_SWIFT_NAME(CGContext.setFillColor(self:gray:alpha:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Selects a device-gray stroke color.
CG_EXTERN void CGContextSetGrayStrokeColor(CGContextRef _Nullable c, CGFloat gray, CGFloat alpha)
    CF_SWIFT_NAME(CGContext.setStrokeColor(self:gray:alpha:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Selects a device-CMYK fill color.
CG_EXTERN void CGContextSetCMYKFillColor(CGContextRef _Nullable c, CGFloat cyan, CGFloat magenta, CGFloat yellow, CGFloat black, CGFloat alpha)
    CF_SWIFT_NAME(CGContext.setFillColor(self:cyan:magenta:yellow:black:alpha:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Selects a device-CMYK stroke color.
CG_EXTERN void CGContextSetCMYKStrokeColor(CGContextRef _Nullable c, CGFloat cyan, CGFloat magenta, CGFloat yellow, CGFloat black, CGFloat alpha)
    CF_SWIFT_NAME(CGContext.setStrokeColor(self:cyan:magenta:yellow:black:alpha:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the fill color and space using a color object.
CG_EXTERN void CGContextSetFillColorWithColor(CGContextRef _Nullable c, CGColorRef _Nonnull color)
    CF_SWIFT_NAME(CGContext.setFillColor(self:_:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Sets the stroke color and space using a color object.
CG_EXTERN void CGContextSetStrokeColorWithColor(CGContextRef _Nullable c, CGColorRef _Nonnull color)
    CF_SWIFT_NAME(CGContext.setStrokeColor(self:_:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Selects a fill color space and resets the color.
CG_EXTERN void CGContextSetFillColorSpace(CGContextRef _Nullable c, CGColorSpaceRef _Nonnull space)
    CF_SWIFT_NAME(CGContext.setFillColorSpace(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Selects a stroke color space and resets the color.
CG_EXTERN void CGContextSetStrokeColorSpace(CGContextRef _Nullable c, CGColorSpaceRef _Nonnull space)
    CF_SWIFT_NAME(CGContext.setStrokeColorSpace(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets fill components in the current fill space.
CG_EXTERN void CGContextSetFillColor(CGContextRef _Nullable c, const CGFloat * _Nonnull components)
    CF_SWIFT_NAME(CGContext.setFillColor(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets stroke components in the current stroke space.
CG_EXTERN void CGContextSetStrokeColor(CGContextRef _Nullable c, const CGFloat * _Nonnull components)
    CF_SWIFT_NAME(CGContext.setStrokeColor(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets global opacity.
CG_EXTERN void CGContextSetAlpha(CGContextRef _Nullable c, CGFloat alpha)
    CF_SWIFT_NAME(CGContext.setAlpha(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the stroke width.
CG_EXTERN void CGContextSetLineWidth(CGContextRef _Nullable c, CGFloat width)
    CF_SWIFT_NAME(CGContext.setLineWidth(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Controls drawing antialiasing.
CG_EXTERN void CGContextSetShouldAntialias(CGContextRef _Nullable c, bool shouldAntialias)
    CF_SWIFT_NAME(CGContext.setShouldAntialias(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Paints a rectangle using the current fill.
CG_EXTERN void CGContextFillRect(CGContextRef _Nullable c, CGRect rect)
    CF_SWIFT_NAME(CGContext.fill(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Paints a rectangle using the current stroke.
CG_EXTERN void CGContextStrokeRect(CGContextRef _Nullable c, CGRect rect)
    CF_SWIFT_NAME(CGContext.stroke(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Clears the rectangle to transparent.
CG_EXTERN void CGContextClearRect(CGContextRef _Nullable c, CGRect rect)
    CF_SWIFT_NAME(CGContext.clear(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the current transformation matrix.
CG_EXTERN CGAffineTransform CGContextGetCTM(CGContextRef _Nullable c)
    CF_SWIFT_NAME(getter:CGContext.ctm(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Appends the specified transformation.
CG_EXTERN void CGContextConcatCTM(CGContextRef _Nullable c, CGAffineTransform transform)
    CF_SWIFT_NAME(CGContext.concatenate(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Translates subsequent drawing.
CG_EXTERN void CGContextTranslateCTM(CGContextRef _Nullable c, CGFloat tx, CGFloat ty)
    CF_SWIFT_NAME(CGContext.translateBy(self:x:y:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Scales subsequent drawing.
CG_EXTERN void CGContextScaleCTM(CGContextRef _Nullable c, CGFloat sx, CGFloat sy)
    CF_SWIFT_NAME(CGContext.scaleBy(self:x:y:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Rotates subsequent drawing.
CG_EXTERN void CGContextRotateCTM(CGContextRef _Nullable c, CGFloat angle)
    CF_SWIFT_NAME(CGContext.rotate(self:by:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Starts an empty path.
CG_EXTERN void CGContextBeginPath(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.beginPath(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Closes the current subpath.
CG_EXTERN void CGContextClosePath(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.closePath(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Starts a subpath at the point.
CG_EXTERN void CGContextMoveToPoint(CGContextRef _Nullable c, CGFloat x, CGFloat y)
    CF_SWIFT_NAME(CGContext.__moveTo(self:x:y:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds a straight line from the current point.
CG_EXTERN void CGContextAddLineToPoint(CGContextRef _Nullable c, CGFloat x, CGFloat y)
    CF_SWIFT_NAME(CGContext.__addLineTo(self:x:y:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds a cubic Bézier curve.
CG_EXTERN void CGContextAddCurveToPoint(CGContextRef _Nullable c, CGFloat cp1x, CGFloat cp1y, CGFloat cp2x, CGFloat cp2y, CGFloat x, CGFloat y)
    CF_SWIFT_NAME(CGContext.__addCurveTo(self:cp1x:cp1y:cp2x:cp2y:endingAtX:y:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds a quadratic Bézier curve.
CG_EXTERN void CGContextAddQuadCurveToPoint(CGContextRef _Nullable c, CGFloat cpx, CGFloat cpy, CGFloat x, CGFloat y)
    CF_SWIFT_NAME(CGContext.__addQuadCurveTo(self:cpx:cpy:endingAtX:y:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds the outline of a rectangle.
CG_EXTERN void CGContextAddRect(CGContextRef _Nullable c, CGRect rect)
    CF_SWIFT_NAME(CGContext.addRect(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds the outline of an ellipse.
CG_EXTERN void CGContextAddEllipseInRect(CGContextRef _Nullable c, CGRect rect)
    CF_SWIFT_NAME(CGContext.addEllipse(self:in:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Fills the current path using nonzero winding.
CG_EXTERN void CGContextFillPath(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.__fillPath(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Fills the current path using even-odd winding.
CG_EXTERN void CGContextEOFillPath(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.__eoFillPath(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Strokes the current path.
CG_EXTERN void CGContextStrokePath(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.strokePath(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Restricts the clip to the current path.
CG_EXTERN void CGContextClip(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.__clip(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Restricts the clip to a rectangle.
CG_EXTERN void CGContextClipToRect(CGContextRef _Nullable c, CGRect rect)
    CF_SWIFT_NAME(CGContext.clip(self:to:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the bounding box of the clip in user coordinates.
CG_EXTERN CGRect CGContextGetClipBoundingBox(CGContextRef _Nullable c)
    CF_SWIFT_NAME(getter:CGContext.boundingBoxOfClipPath(self:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Paints an image within a rectangle.
CG_EXTERN void CGContextDrawImage(CGContextRef _Nullable c, CGRect rect, CGImageRef _Nullable image)
    CF_SWIFT_NAME(CGContext.__draw(self:in:image:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Adds a collection of rectangles.
CG_EXTERN void CGContextAddRects(CGContextRef _Nullable c, const CGRect * _Nullable rects, size_t count)
    CF_SWIFT_NAME(CGContext.__addRects(self:_:count:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds connected points.
CG_EXTERN void CGContextAddLines(CGContextRef _Nullable c, const CGPoint * _Nullable points, size_t count)
    CF_SWIFT_NAME(CGContext.__addLines(self:between:count:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds an arc around a center.
CG_EXTERN void CGContextAddArc(CGContextRef _Nullable c, CGFloat x, CGFloat y, CGFloat radius, CGFloat startAngle, CGFloat endAngle, int clockwise)
    CF_SWIFT_NAME(CGContext.__addArc(self:centerX:y:radius:startAngle:endAngle:clockwise:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Adds an arc tangent to two line segments.
CG_EXTERN void CGContextAddArcToPoint(CGContextRef _Nullable c, CGFloat x1, CGFloat y1, CGFloat x2, CGFloat y2, CGFloat radius)
    CF_SWIFT_NAME(CGContext.__addArc(self:x1:y1:x2:y2:radius:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Appends a path in the current user coordinate system.
CG_EXTERN void CGContextAddPath(CGContextRef _Nullable c, CGPathRef _Nonnull path)
    CF_SWIFT_NAME(CGContext.addPath(self:_:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// Reports whether a path has been started.
CG_EXTERN bool CGContextIsPathEmpty(CGContextRef _Nullable c)
    CF_SWIFT_NAME(getter:CGContext.isPathEmpty(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the current point in user space.
CG_EXTERN CGPoint CGContextGetPathCurrentPoint(CGContextRef _Nullable c)
    CF_SWIFT_NAME(getter:CGContext.currentPointOfPath(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the bounds of path elements and control points.
CG_EXTERN CGRect CGContextGetPathBoundingBox(CGContextRef _Nullable c)
    CF_SWIFT_NAME(getter:CGContext.boundingBoxOfPath(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Makes an immutable copy of the current path.
CG_EXTERN CGPathRef _Nullable CGContextCopyPath(CGContextRef _Nullable c)
    CF_SWIFT_NAME(getter:CGContext.path(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// Tests whether a point lies in the region painted by a path.
CG_EXTERN bool CGContextPathContainsPoint(CGContextRef _Nullable c, CGPoint point, CGPathDrawingMode mode)
    CF_SWIFT_NAME(CGContext.pathContains(self:_:mode:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Paints the current path and clears it.
CG_EXTERN void CGContextDrawPath(CGContextRef _Nullable c, CGPathDrawingMode mode)
    CF_SWIFT_NAME(CGContext.drawPath(self:using:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Clips to the even-odd interior of the current path.
CG_EXTERN void CGContextEOClip(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.__eoClip(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Replaces the path with the outline of its stroked area.
CG_EXTERN void CGContextReplacePathWithStrokedPath(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.replacePathWithStrokedPath(self:)) API_AVAILABLE(macos(10.4), ios(2.0));


/// Paints a linear gradient along the specified axis.
CG_EXTERN void CGContextDrawLinearGradient(CGContextRef _Nullable context, CGGradientRef _Nonnull gradient,
    CGPoint startPoint, CGPoint endPoint, CGGradientDrawingOptions options)
    CF_SWIFT_NAME(CGContext.drawLinearGradient(self:_:start:end:options:)) API_AVAILABLE(macos(10.5), ios(2.0));

/// Paints a radial gradient varying between the specified circles.
CG_EXTERN void CGContextDrawRadialGradient(CGContextRef _Nullable context, CGGradientRef _Nonnull gradient,
    CGPoint startCenter, CGFloat startRadius, CGPoint endCenter, CGFloat endRadius, CGGradientDrawingOptions options)
    CF_SWIFT_NAME(CGContext.drawRadialGradient(self:_:startCenter:startRadius:endCenter:endRadius:options:)) API_AVAILABLE(macos(10.5), ios(2.0));

/// Paints a caller-defined shading.
CG_EXTERN void CGContextDrawShading(CGContextRef _Nullable context, CGShadingRef _Nonnull shading)
    CF_SWIFT_NAME(CGContext.drawShading(self:_:)) API_AVAILABLE(macos(10.2), ios(2.0));

/// Sets the room added after each glyph.
CG_EXTERN void CGContextSetCharacterSpacing(CGContextRef _Nullable c, CGFloat spacing)
    CF_SWIFT_NAME(CGContext.setCharacterSpacing(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Moves where the next text goes.
CG_EXTERN void CGContextSetTextPosition(CGContextRef _Nullable c, CGFloat x, CGFloat y)
    CF_SWIFT_NAME(CGContext.__setTextPosition(self:x:y:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns where the next text goes.
CG_EXTERN CGPoint CGContextGetTextPosition(CGContextRef _Nullable c)
    CF_SWIFT_NAME(getter:CGContext.__textPosition(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the matrix that turns text space into user space, with the text position in it.
CG_EXTERN void CGContextSetTextMatrix(CGContextRef _Nullable c, CGAffineTransform t)
    CF_SWIFT_NAME(setter:CGContext.textMatrix(self:newValue:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the text matrix.
CG_EXTERN CGAffineTransform CGContextGetTextMatrix(CGContextRef _Nullable c)
    CF_SWIFT_NAME(getter:CGContext.textMatrix(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets how glyphs are painted.
CG_EXTERN void CGContextSetTextDrawingMode(CGContextRef _Nullable c, CGTextDrawingMode mode)
    CF_SWIFT_NAME(CGContext.setTextDrawingMode(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the font glyphs are drawn in.
CG_EXTERN void CGContextSetFont(CGContextRef _Nullable c, CGFontRef _Nonnull font)
    CF_SWIFT_NAME(CGContext.setFont(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the size glyphs are drawn at.
CG_EXTERN void CGContextSetFontSize(CGContextRef _Nullable c, CGFloat size)
    CF_SWIFT_NAME(CGContext.setFontSize(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Draws glyphs, each at a place in text space.
CG_EXTERN void CGContextShowGlyphsAtPositions(CGContextRef _Nullable c, const CGGlyph * _Nullable glyphs, const CGPoint * _Nullable Lpositions, size_t count)
    CF_SWIFT_NAME(CGContext.__showGlyphs(self:_:atPositions:count:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Asks for smoothed fonts.
CG_EXTERN void CGContextSetShouldSmoothFonts(CGContextRef _Nullable c, bool shouldSmoothFonts)
    CF_SWIFT_NAME(CGContext.setShouldSmoothFonts(self:_:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// Lets fonts be smoothed.
CG_EXTERN void CGContextSetAllowsFontSmoothing(CGContextRef _Nullable c, bool allowsFontSmoothing)
    CF_SWIFT_NAME(CGContext.setAllowsFontSmoothing(self:_:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// Asks for glyphs between pixels.
CG_EXTERN void CGContextSetShouldSubpixelPositionFonts(CGContextRef _Nullable c, bool shouldSubpixelPositionFonts)
    CF_SWIFT_NAME(CGContext.setShouldSubpixelPositionFonts(self:_:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Lets glyphs be between pixels.
CG_EXTERN void CGContextSetAllowsFontSubpixelPositioning(CGContextRef _Nullable c, bool allowsFontSubpixelPositioning)
    CF_SWIFT_NAME(CGContext.setAllowsFontSubpixelPositioning(self:_:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Asks for glyphs at the nearest parts of pixels.
CG_EXTERN void CGContextSetShouldSubpixelQuantizeFonts(CGContextRef _Nullable c, bool shouldSubpixelQuantizeFonts)
    CF_SWIFT_NAME(CGContext.setShouldSubpixelQuantizeFonts(self:_:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Lets glyphs be at the nearest parts of pixels.
CG_EXTERN void CGContextSetAllowsFontSubpixelQuantization(CGContextRef _Nullable c, bool allowsFontSubpixelQuantization)
    CF_SWIFT_NAME(CGContext.setAllowsFontSubpixelQuantization(self:_:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Sets the font of text by name, its size and what its bytes are.
CG_EXTERN void CGContextSelectFont(CGContextRef _Nullable c, const char * _Nullable name, CGFloat size, CGTextEncoding textEncoding) API_DEPRECATED("Core Text draws text", macos(10.0, 10.9), ios(2.0, 7.0));
/// Draws text at the text position.
CG_EXTERN void CGContextShowText(CGContextRef _Nullable c, const char * _Nullable string, size_t length) API_DEPRECATED("Core Text draws text", macos(10.0, 10.9), ios(2.0, 7.0));
/// Draws text at a place.
CG_EXTERN void CGContextShowTextAtPoint(CGContextRef _Nullable c, CGFloat x, CGFloat y, const char * _Nullable string, size_t length) API_DEPRECATED("Core Text draws text", macos(10.0, 10.9), ios(2.0, 7.0));
/// Draws glyphs at the text position.
CG_EXTERN void CGContextShowGlyphs(CGContextRef _Nullable c, const CGGlyph * _Nullable g, size_t count) API_DEPRECATED("Core Text draws text", macos(10.0, 10.9), ios(2.0, 7.0));
/// Draws glyphs at a place.
CG_EXTERN void CGContextShowGlyphsAtPoint(CGContextRef _Nullable c, CGFloat x, CGFloat y, const CGGlyph * _Nullable glyphs, size_t count) API_DEPRECATED("Core Text draws text", macos(10.0, 10.9), ios(2.0, 7.0));
/// Draws glyphs, each as far from the last as is given.
CG_EXTERN void CGContextShowGlyphsWithAdvances(CGContextRef _Nullable c, const CGGlyph * _Nullable glyphs, const CGSize * _Nullable advances, size_t count) API_DEPRECATED("Core Text draws text", macos(10.0, 10.9), ios(2.0, 7.0));

// Declared for those that call them; this framework does not have them yet.

/// Sets how a line ends.
CG_EXTERN void CGContextSetLineCap(CGContextRef _Nullable c, CGLineCap cap)
    CF_SWIFT_NAME(CGContext.setLineCap(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets how two lines meet.
CG_EXTERN void CGContextSetLineJoin(CGContextRef _Nullable c, CGLineJoin join)
    CF_SWIFT_NAME(CGContext.setLineJoin(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets how long a mitered corner can be, in line widths.
CG_EXTERN void CGContextSetMiterLimit(CGContextRef _Nullable c, CGFloat limit)
    CF_SWIFT_NAME(CGContext.setMiterLimit(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets the lengths of a line's dashes and gaps, and how far into them it starts.
CG_EXTERN void CGContextSetLineDash(CGContextRef _Nullable c, CGFloat phase, const CGFloat * _Nullable lengths, size_t count)
    CF_SWIFT_NAME(CGContext.__setLineDash(self:phase:lengths:count:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets how far a curve can be from the lines it is drawn with, in pixels.
CG_EXTERN void CGContextSetFlatness(CGContextRef _Nullable c, CGFloat distance)
    CF_SWIFT_NAME(CGContext.setFlatness(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets how drawing is mixed with what is there.
CG_EXTERN void CGContextSetBlendMode(CGContextRef _Nullable c, CGBlendMode mode)
    CF_SWIFT_NAME(CGContext.setBlendMode(self:_:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Sets how colors outside the context's range are brought into it.
CG_EXTERN void CGContextSetRenderingIntent(CGContextRef _Nullable c, CGColorRenderingIntent intent)
    CF_SWIFT_NAME(CGContext.setRenderingIntent(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Moves where patterns start.
CG_EXTERN void CGContextSetPatternPhase(CGContextRef _Nullable c, CGSize offset)
    CF_SWIFT_NAME(CGContext.setPatternPhase(self:_:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// How images are resampled.
CG_EXTERN CGInterpolationQuality CGContextGetInterpolationQuality(CGContextRef _Nullable c)
    CF_SWIFT_NAME(getter:CGContext.interpolationQuality(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Sets how images are resampled.
CG_EXTERN void CGContextSetInterpolationQuality(CGContextRef _Nullable c, CGInterpolationQuality quality)
    CF_SWIFT_NAME(setter:CGContext.interpolationQuality(self:newValue:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Gives drawing a shadow of a color; none if the color is null.
CG_EXTERN void CGContextSetShadowWithColor(CGContextRef _Nullable c, CGSize offset, CGFloat blur, CGColorRef _Nullable color)
    CF_SWIFT_NAME(CGContext.setShadow(self:offset:blur:color:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Gives drawing a black shadow, a third opaque.
CG_EXTERN void CGContextSetShadow(CGContextRef _Nullable c, CGSize offset, CGFloat blur)
    CF_SWIFT_NAME(CGContext.setShadow(self:offset:blur:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Fills several rectangles.
CG_EXTERN void CGContextFillRects(CGContextRef _Nullable c, const CGRect * _Nullable rects, size_t count)
    CF_SWIFT_NAME(CGContext.__fill(self:_:count:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Strokes a rectangle with a line of a width.
CG_EXTERN void CGContextStrokeRectWithWidth(CGContextRef _Nullable c, CGRect rect, CGFloat width)
    CF_SWIFT_NAME(CGContext.stroke(self:_:width:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Fills the ellipse that fits a rectangle.
CG_EXTERN void CGContextFillEllipseInRect(CGContextRef _Nullable c, CGRect rect)
    CF_SWIFT_NAME(CGContext.fillEllipse(self:in:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Strokes the ellipse that fits a rectangle.
CG_EXTERN void CGContextStrokeEllipseInRect(CGContextRef _Nullable c, CGRect rect)
    CF_SWIFT_NAME(CGContext.strokeEllipse(self:in:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Strokes a line between each two points.
CG_EXTERN void CGContextStrokeLineSegments(CGContextRef _Nullable c, const CGPoint * _Nullable points, size_t count)
    CF_SWIFT_NAME(CGContext.__strokeLineSegments(self:between:count:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Drops the clip of the current state, all of it.
CG_EXTERN void CGContextResetClip(CGContextRef _Nonnull c)
    CF_SWIFT_NAME(CGContext.resetClip(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Restricts the clip by a mask drawn in a rectangle.
CG_EXTERN void CGContextClipToMask(CGContextRef _Nullable c, CGRect rect, CGImageRef _Nonnull mask)
    CF_SWIFT_NAME(CGContext.clip(self:to:mask:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Restricts the clip to what several rectangles cover.
CG_EXTERN void CGContextClipToRects(CGContextRef _Nullable c, const CGRect * _Nonnull rects, size_t count)
    CF_SWIFT_NAME(CGContext.__clip(self:to:count:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Fills the clip with copies of an image, one of them in the rectangle.
CG_EXTERN void CGContextDrawTiledImage(CGContextRef _Nullable c, CGRect rect, CGImageRef _Nullable image)
    CF_SWIFT_NAME(CGContext.__draw(self:in:byTiling:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Draws an image with a method of tone mapping; false if it can't be.
CG_EXTERN bool CGContextDrawImageApplyingToneMapping(CGContextRef _Nonnull c, CGRect rect, CGImageRef _Nonnull image, CGToneMapping method, CFDictionaryRef _Nullable options)
    CF_SWIFT_NAME(CGContext.__draw(self:in:image:applying:options:)) API_AVAILABLE(macos(15.0), ios(18.0));
/// The method of tone mapping that images are drawn with.
CG_EXTERN CGContentToneMappingInfo CGContextGetContentToneMappingInfo(CGContextRef _Nonnull c)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0));
/// Sets the method of tone mapping that images are drawn with.
CG_EXTERN void CGContextSetContentToneMappingInfo(CGContextRef _Nonnull c, CGContentToneMappingInfo info)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0));
/// Draws a PDF page in user space.
CG_EXTERN void CGContextDrawPDFPage(CGContextRef _Nullable c, CGPDFPageRef _Nonnull page)
    CF_SWIFT_NAME(CGContext.drawPDFPage(self:_:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// Starts a page in a context that has them, of a size if one is given.
CG_EXTERN void CGContextBeginPage(CGContextRef _Nullable c, const CGRect * _Nullable box)
    CF_SWIFT_NAME(CGContext.beginPage(self:mediaBox:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Ends a page.
CG_EXTERN void CGContextEndPage(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.endPage(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Has what is drawn reach its destination now.
CG_EXTERN void CGContextFlush(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.flush(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Marks what is drawn as due at its destination.
CG_EXTERN void CGContextSynchronize(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.synchronize(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Starts a group that is drawn as one thing, with the shadow, opacity and blend mode set now.
CG_EXTERN void CGContextBeginTransparencyLayer(CGContextRef _Nullable c, CFDictionaryRef _Nullable unused)
    CF_SWIFT_NAME(CGContext.beginTransparencyLayer(self:auxiliaryInfo:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// The same for a group that stays in a rectangle.
CG_EXTERN void CGContextBeginTransparencyLayerWithRect(CGContextRef _Nullable c, CGRect rect, CFDictionaryRef _Nullable unused)
    CF_SWIFT_NAME(CGContext.beginTransparencyLayer(self:in:auxiliaryInfo:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Ends the group and draws it.
CG_EXTERN void CGContextEndTransparencyLayer(CGContextRef _Nullable c)
    CF_SWIFT_NAME(CGContext.endTransparencyLayer(self:)) API_AVAILABLE(macos(10.3), ios(2.0));
/// What takes user space to the pixels.
CG_EXTERN CGAffineTransform CGContextGetUserSpaceToDeviceSpaceTransform(CGContextRef _Nullable c)
    CF_SWIFT_NAME(getter:CGContext.userSpaceToDeviceSpaceTransform(self:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Takes a point to device space.
CG_EXTERN CGPoint CGContextConvertPointToDeviceSpace(CGContextRef _Nullable c, CGPoint point)
    CF_SWIFT_NAME(CGContext.convertToDeviceSpace(self:_:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Takes a point from device space.
CG_EXTERN CGPoint CGContextConvertPointToUserSpace(CGContextRef _Nullable c, CGPoint point)
    CF_SWIFT_NAME(CGContext.convertToUserSpace(self:_:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Takes a size, which no translation changes, to device space.
CG_EXTERN CGSize CGContextConvertSizeToDeviceSpace(CGContextRef _Nullable c, CGSize size)
    CF_SWIFT_NAME(CGContext.convertToDeviceSpace(self:_:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Takes a size, which no translation changes, from device space.
CG_EXTERN CGSize CGContextConvertSizeToUserSpace(CGContextRef _Nullable c, CGSize size)
    CF_SWIFT_NAME(CGContext.convertToUserSpace(self:_:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Takes a rectangle, as the bounds of what it becomes, to device space.
CG_EXTERN CGRect CGContextConvertRectToDeviceSpace(CGContextRef _Nullable c, CGRect rect)
    CF_SWIFT_NAME(CGContext.convertToDeviceSpace(self:_:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Takes a rectangle, as the bounds of what it becomes, from device space.
CG_EXTERN CGRect CGContextConvertRectToUserSpace(CGContextRef _Nullable c, CGRect rect)
    CF_SWIFT_NAME(CGContext.convertToUserSpace(self:_:)) API_AVAILABLE(macos(10.4), ios(2.0));

CF_IMPLICIT_BRIDGING_DISABLED
