#pragma once
#include <os/availability.h>
#import <MapKit/MKOverlayPathRenderer.h>
#import <MapKit/MKPolygon.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKPolygonRenderer : MKOverlayPathRenderer
- (nonnull instancetype)initWithPolygon:(nonnull MKPolygon *)polygon;
@property (readonly, nonatomic) MKPolygon * _Nonnull polygon;
@property (assign, nonatomic) CGFloat strokeStart API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@property (assign, nonatomic) CGFloat strokeEnd API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
