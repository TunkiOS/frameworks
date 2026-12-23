#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>
#import <MapKit/MKOverlay.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Draws a shape. The subclasses are the kinds.
__attribute__((visibility("default"))) API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKOverlayRenderer : NSObject
/// Makes one for a shape.
- (nonnull instancetype)initWithOverlay:(nonnull id<MKOverlay>)overlay __attribute__((objc_designated_initializer));
/// The shape.
@property (readonly, nonatomic) id<MKOverlay> _Nonnull overlay;
/// Where a point of the map is for this renderer.
- (CGPoint)pointForMapPoint:(MKMapPoint)mapPoint;
/// Which point of the map is at one of this renderer.
- (MKMapPoint)mapPointForPoint:(CGPoint)point;
/// Where a rectangle of the map is for this renderer.
- (CGRect)rectForMapRect:(MKMapRect)mapRect;
/// Which rectangle of the map is at one of this renderer.
- (MKMapRect)mapRectForRect:(CGRect)rect;
/// Whether it has what it needs to draw.
- (BOOL)canDrawMapRect:(MKMapRect)mapRect zoomScale:(MKZoomScale)zoomScale;
/// Draws a part of the shape. It can be called on any thread.
- (void)drawMapRect:(MKMapRect)mapRect zoomScale:(MKZoomScale)zoomScale inContext:(nonnull CGContextRef)context;
/// Draws everything again soon.
- (void)setNeedsDisplay;
/// Draws a rectangle again soon.
- (void)setNeedsDisplayInMapRect:(MKMapRect)mapRect;
/// Draws a rectangle again soon, at one scale.
- (void)setNeedsDisplayInMapRect:(MKMapRect)mapRect zoomScale:(MKZoomScale)zoomScale;
/// How opaque it is, from 0 to 1.
@property (atomic) CGFloat alpha;
/// How many pixels a point has.
@property (readonly, atomic) CGFloat contentScaleFactor;
/// How it goes with what is below.
@property (assign, nonatomic) CGBlendMode blendMode API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(macCatalyst, macos, watchos);
@end

/// How wide a road is drawn at a scale.
__attribute__((visibility("default"))) extern CGFloat MKRoadWidthAtZoomScale(MKZoomScale zoomScale) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif
