#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKOverlayPathRenderer.h>
#import <MapKit/MKPolyline.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Draws a line.
__attribute__((visibility("default"))) API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKPolylineRenderer : MKOverlayPathRenderer
/// Makes one for a line.
- (nonnull instancetype)initWithPolyline:(nonnull MKPolyline *)polyline;
/// The line.
@property (readonly, nonatomic) MKPolyline * _Nonnull polyline;
/// Where the line starts, from 0 to 1.
@property (assign, nonatomic) CGFloat strokeStart API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Where the line ends, from 0 to 1.
@property (assign, nonatomic) CGFloat strokeEnd API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
