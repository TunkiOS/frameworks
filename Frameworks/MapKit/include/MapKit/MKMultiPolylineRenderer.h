#pragma once
#include <os/availability.h>
#import <MapKit/MKMultiPolyline.h>
#import <MapKit/MKOverlayPathRenderer.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Draws several lines.
API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15)) API_UNAVAILABLE(watchos)
@interface MKMultiPolylineRenderer : MKOverlayPathRenderer
/// Makes one for some lines.
- (nonnull instancetype)initWithMultiPolyline:(nonnull MKMultiPolyline *)multiPolyline;
/// The lines.
@property (readonly, nonatomic) MKMultiPolyline * _Nonnull multiPolyline;
@end

#ifdef __cplusplus
}
#endif
