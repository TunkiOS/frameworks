#pragma once
#include <CoreGraphics/CGAffineTransform.h>
#include <CoreGraphics/CGColorSpace.h>
#include <CoreGraphics/CGImage.h>

/// An opaque graphics drawing destination.
typedef struct CGContext *CGContextRef;

/// Retains a graphics context.
extern CGContextRef CGContextRetain(CGContextRef c);
/// Releases a graphics context.
extern void CGContextRelease(CGContextRef c);
/// Saves the current drawing state.
extern void CGContextSaveGState(CGContextRef c);
/// Restores the previously saved state.
extern void CGContextRestoreGState(CGContextRef c);
/// Sets the red, green, blue and alpha components of the fill.
extern void CGContextSetRGBFillColor(CGContextRef c, CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha);
/// Sets the red, green, blue and alpha components of the stroke.
extern void CGContextSetRGBStrokeColor(CGContextRef c, CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha);
/// Sets global opacity.
extern void CGContextSetAlpha(CGContextRef c, CGFloat alpha);
/// Sets the stroke width.
extern void CGContextSetLineWidth(CGContextRef c, CGFloat width);
/// Controls drawing antialiasing.
extern void CGContextSetShouldAntialias(CGContextRef c, bool shouldAntialias);
/// Paints a rectangle using the current fill.
extern void CGContextFillRect(CGContextRef c, CGRect rect);
/// Paints a rectangle using the current stroke.
extern void CGContextStrokeRect(CGContextRef c, CGRect rect);
/// Clears the rectangle to transparent.
extern void CGContextClearRect(CGContextRef c, CGRect rect);
/// Returns the current transformation matrix.
extern CGAffineTransform CGContextGetCTM(CGContextRef c);
/// Appends the specified transformation.
extern void CGContextConcatCTM(CGContextRef c, CGAffineTransform transform);
/// Translates subsequent drawing.
extern void CGContextTranslateCTM(CGContextRef c, CGFloat tx, CGFloat ty);
/// Scales subsequent drawing.
extern void CGContextScaleCTM(CGContextRef c, CGFloat sx, CGFloat sy);
/// Rotates subsequent drawing.
extern void CGContextRotateCTM(CGContextRef c, CGFloat angle);
/// Starts an empty path.
extern void CGContextBeginPath(CGContextRef c);
/// Closes the current subpath.
extern void CGContextClosePath(CGContextRef c);
/// Starts a subpath at the point.
extern void CGContextMoveToPoint(CGContextRef c, CGFloat x, CGFloat y);
/// Adds a straight line from the current point.
extern void CGContextAddLineToPoint(CGContextRef c, CGFloat x, CGFloat y);
/// Adds a cubic Bézier curve.
extern void CGContextAddCurveToPoint(CGContextRef c, CGFloat cp1x, CGFloat cp1y, CGFloat cp2x, CGFloat cp2y, CGFloat x, CGFloat y);
/// Adds a quadratic Bézier curve.
extern void CGContextAddQuadCurveToPoint(CGContextRef c, CGFloat cpx, CGFloat cpy, CGFloat x, CGFloat y);
/// Adds the outline of a rectangle.
extern void CGContextAddRect(CGContextRef c, CGRect rect);
/// Adds the outline of an ellipse.
extern void CGContextAddEllipseInRect(CGContextRef c, CGRect rect);
/// Fills the current path using nonzero winding.
extern void CGContextFillPath(CGContextRef c);
/// Fills the current path using even-odd winding.
extern void CGContextEOFillPath(CGContextRef c);
/// Strokes the current path.
extern void CGContextStrokePath(CGContextRef c);
/// Restricts the clip to the current path.
extern void CGContextClip(CGContextRef c);
/// Restricts the clip to a rectangle.
extern void CGContextClipToRect(CGContextRef c, CGRect rect);
/// Returns the bounding box of the clip in user coordinates.
extern CGRect CGContextGetClipBoundingBox(CGContextRef c);
/// Paints an image within a rectangle.
extern void CGContextDrawImage(CGContextRef c, CGRect rect, CGImageRef image);
