#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#if !TARGET_OS_OSX
#import <MapKit/MKOverlayView.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A view that fills and strokes a path, before there were renderers.
API_DEPRECATED("No longer supported.", ios(4.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface MKOverlayPathView : MKOverlayView
/// The color inside the path. Without one, it is not filled.
@property (strong) UIColor *fillColor API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// The color of the line. Without one, there is no line.
@property (strong) UIColor *strokeColor API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// The width of the line in points. 0 is as wide as a road.
@property CGFloat lineWidth API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// How the parts of the line meet. Round at first.
@property CGLineJoin lineJoin API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// How the line ends. Round at first.
@property CGLineCap lineCap API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// How long the points of sharp corners can be.
@property CGFloat miterLimit API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// How far into the pattern the line starts.
@property CGFloat lineDashPhase API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// The lengths of dashes and of the gaps between them.
@property (copy) NSArray *lineDashPattern API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// Makes the path and sets it. Subclasses do this.
- (void)createPath API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// What is drawn, which createPath makes when it is needed.
@property CGPathRef path API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// Forgets the path, so that it is made again.
- (void)invalidatePath API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// Prepares a context with the line's color, width and pattern.
- (void)applyStrokePropertiesToContext:(CGContextRef)context atZoomScale:(MKZoomScale)zoomScale API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// Prepares a context with the color to fill with.
- (void)applyFillPropertiesToContext:(CGContextRef)context atZoomScale:(MKZoomScale)zoomScale API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// Strokes a path.
- (void)strokePath:(CGPathRef)path inContext:(CGContextRef)context API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// Fills a path.
- (void)fillPath:(CGPathRef)path inContext:(CGContextRef)context API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
@end

#ifdef __cplusplus
}
#endif
#endif
