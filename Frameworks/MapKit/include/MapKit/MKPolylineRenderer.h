#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKOverlayPathRenderer.h>
#import <MapKit/MKPolyline.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKPolylineRenderer : MKOverlayPathRenderer
- (nonnull instancetype)initWithPolyline:(nonnull MKPolyline *)polyline;
@property (readonly, nonatomic) MKPolyline * _Nonnull polyline;
@property (assign, nonatomic) CGFloat strokeStart API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@property (assign, nonatomic) CGFloat strokeEnd API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
