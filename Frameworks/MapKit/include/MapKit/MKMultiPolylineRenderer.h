#pragma once
#include <os/availability.h>
#import <MapKit/MKMultiPolyline.h>
#import <MapKit/MKOverlayPathRenderer.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15)) API_UNAVAILABLE(watchos)
@interface MKMultiPolylineRenderer : MKOverlayPathRenderer
- (nonnull instancetype)initWithMultiPolyline:(nonnull MKMultiPolyline *)multiPolyline;
@property (readonly, nonatomic) MKMultiPolyline * _Nonnull multiPolyline;
@end

#ifdef __cplusplus
}
#endif
