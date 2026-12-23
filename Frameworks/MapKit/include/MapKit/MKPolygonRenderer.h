#pragma once
#include <os/availability.h>
#import <MapKit/MKOverlayPathRenderer.h>
#import <MapKit/MKPolygon.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Draws a polygon.
__attribute__((visibility("default"))) API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKPolygonRenderer : MKOverlayPathRenderer
/// Makes one for a polygon.
- (nonnull instancetype)initWithPolygon:(nonnull MKPolygon *)polygon;
/// The polygon.
@property (readonly, nonatomic) MKPolygon * _Nonnull polygon;
/// Where the line starts, from 0 to 1.
@property (assign, nonatomic) CGFloat strokeStart API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Where the line ends, from 0 to 1.
@property (assign, nonatomic) CGFloat strokeEnd API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
