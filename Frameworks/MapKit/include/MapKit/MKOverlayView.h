#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#if !TARGET_OS_OSX
#import <MapKit/MKGeometry.h>
#import <MapKit/MKOverlay.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A view that draws an overlay, before there were renderers.
API_DEPRECATED("No longer supported.", ios(4.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface MKOverlayView : UIView
/// Makes the view of an overlay.
- (instancetype)initWithOverlay:(id<MKOverlay>)overlay __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// The overlay that is drawn.
@property (readonly, nonatomic) id<MKOverlay> overlay API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// Where a point of the map is in the view.
- (CGPoint)pointForMapPoint:(MKMapPoint)mapPoint API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// The point of the map at a place in the view.
- (MKMapPoint)mapPointForPoint:(CGPoint)point API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// Where a rectangle of the map is in the view.
- (CGRect)rectForMapRect:(MKMapRect)mapRect API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// The rectangle of the map for one in the view.
- (MKMapRect)mapRectForRect:(CGRect)rect API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// Whether there is something to draw in a part of the map. The answer is yes unless a subclass knows better.
- (BOOL)canDrawMapRect:(MKMapRect)mapRect zoomScale:(MKZoomScale)zoomScale API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// Draws a part of the map. Subclasses do this.
- (void)drawMapRect:(MKMapRect)mapRect zoomScale:(MKZoomScale)zoomScale inContext:(CGContextRef)context API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// Asks to draw a part of the map again.
- (void)setNeedsDisplayInMapRect:(MKMapRect)mapRect API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// Asks to draw a part of the map again at one scale.
- (void)setNeedsDisplayInMapRect:(MKMapRect)mapRect zoomScale:(MKZoomScale)zoomScale API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
@end

#ifdef __cplusplus
}
#endif
#endif
