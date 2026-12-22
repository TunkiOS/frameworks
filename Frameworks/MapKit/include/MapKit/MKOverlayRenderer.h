#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>
#import <MapKit/MKOverlay.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKOverlayRenderer : NSObject
- (nonnull instancetype)initWithOverlay:(nonnull id<MKOverlay>)overlay __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) id<MKOverlay> _Nonnull overlay;
- (CGPoint)pointForMapPoint:(MKMapPoint)mapPoint;
- (MKMapPoint)mapPointForPoint:(CGPoint)point;
- (CGRect)rectForMapRect:(MKMapRect)mapRect;
- (MKMapRect)mapRectForRect:(CGRect)rect;
- (BOOL)canDrawMapRect:(MKMapRect)mapRect zoomScale:(MKZoomScale)zoomScale;
- (void)drawMapRect:(MKMapRect)mapRect zoomScale:(MKZoomScale)zoomScale inContext:(nonnull CGContextRef)context;
- (void)setNeedsDisplay;
- (void)setNeedsDisplayInMapRect:(MKMapRect)mapRect;
- (void)setNeedsDisplayInMapRect:(MKMapRect)mapRect zoomScale:(MKZoomScale)zoomScale;
@property (atomic) CGFloat alpha;
@property (readonly, atomic) CGFloat contentScaleFactor;
@property (assign, nonatomic) CGBlendMode blendMode API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(macCatalyst, macos, watchos);
@end

__attribute__((visibility("default"))) extern CGFloat MKRoadWidthAtZoomScale(MKZoomScale zoomScale) API_AVAILABLE(macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif
