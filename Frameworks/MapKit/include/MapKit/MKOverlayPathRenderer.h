#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKOverlayRenderer.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKOverlayPathRenderer : MKOverlayRenderer
@property (strong, nullable) NSColor *fillColor;
@property (strong, nullable) NSColor *strokeColor;
@property CGFloat lineWidth;
@property CGLineJoin lineJoin;
@property CGLineCap lineCap;
@property CGFloat miterLimit;
@property CGFloat lineDashPhase;
@property (copy, nullable) NSArray<NSNumber *> *lineDashPattern;
@property (assign, nonatomic) BOOL shouldRasterize API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
- (void)createPath;
@property (null_resettable) CGPathRef path;
- (void)invalidatePath;
- (void)applyStrokePropertiesToContext:(nonnull CGContextRef)context atZoomScale:(MKZoomScale)zoomScale;
- (void)applyFillPropertiesToContext:(nonnull CGContextRef)context atZoomScale:(MKZoomScale)zoomScale;
- (void)strokePath:(nonnull CGPathRef)path inContext:(nonnull CGContextRef)context;
- (void)fillPath:(nonnull CGPathRef)path inContext:(nonnull CGContextRef)context;
@end

#ifdef __cplusplus
}
#endif
