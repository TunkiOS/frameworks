#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKOverlayRenderer.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Draws a shape that has an outline.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKOverlayPathRenderer : MKOverlayRenderer
/// The color of its inside.
@property (strong, nullable) NSColor *fillColor;
/// The color of its line.
@property (strong, nullable) NSColor *strokeColor;
/// How wide the line is, or 0 for as wide as a road.
@property CGFloat lineWidth;
/// What corners look like.
@property CGLineJoin lineJoin;
/// What ends look like.
@property CGLineCap lineCap;
/// How pointed corners can be.
@property CGFloat miterLimit;
/// Where in the dashes the line starts.
@property CGFloat lineDashPhase;
/// How long dashes and the gaps between them are, or nil for none.
@property (copy, nullable) NSArray<NSNumber *> *lineDashPattern;
/// Whether it is drawn as an image and not as lines.
@property (assign, nonatomic) BOOL shouldRasterize API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
/// Makes the outline. Subclasses do that.
- (void)createPath;
/// The outline.
@property (null_resettable) CGPathRef path;
/// Forgets the outline, so that it is made again.
- (void)invalidatePath;
/// Gets a context ready to draw the line.
- (void)applyStrokePropertiesToContext:(nonnull CGContextRef)context atZoomScale:(MKZoomScale)zoomScale;
/// Gets a context ready to draw the inside.
- (void)applyFillPropertiesToContext:(nonnull CGContextRef)context atZoomScale:(MKZoomScale)zoomScale;
/// Draws the line.
- (void)strokePath:(nonnull CGPathRef)path inContext:(nonnull CGContextRef)context;
/// Draws the inside.
- (void)fillPath:(nonnull CGPathRef)path inContext:(nonnull CGContextRef)context;
@end

#ifdef __cplusplus
}
#endif
