#pragma once
#include <os/availability.h>
#import <MapKit/MKOverlayPathRenderer.h>
#import <MapKit/MKCircle.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Draws a circle.
__attribute__((visibility("default"))) API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKCircleRenderer : MKOverlayPathRenderer
/// Makes one for a circle.
- (nonnull instancetype)initWithCircle:(nonnull MKCircle *)circle;
/// The circle.
@property (readonly, nonatomic) MKCircle * _Nonnull circle;
/// Where the line starts, from 0 to 1.
@property (assign, nonatomic) CGFloat strokeStart API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Where the line ends, from 0 to 1.
@property (assign, nonatomic) CGFloat strokeEnd API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
