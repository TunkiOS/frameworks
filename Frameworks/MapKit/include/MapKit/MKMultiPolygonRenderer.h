#pragma once
#include <os/availability.h>
#import <MapKit/MKMultiPolygon.h>
#import <MapKit/MKOverlayPathRenderer.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15)) API_UNAVAILABLE(watchos)
@interface MKMultiPolygonRenderer : MKOverlayPathRenderer
- (nonnull instancetype)initWithMultiPolygon:(nonnull MKMultiPolygon *)multiPolygon;
@property (readonly, nonatomic) MKMultiPolygon * _Nonnull multiPolygon;
@end

#ifdef __cplusplus
}
#endif
