#pragma once
#include <os/availability.h>
#import <MapKit/MKOverlay.h>
#import <MapKit/MKPolygon.h>
#import <MapKit/MKShape.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Several polygons as one shape.
API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0))
@interface MKMultiPolygon : MKShape <MKOverlay>
/// Makes one.
- (nonnull instancetype)initWithPolygons:(nonnull NSArray<MKPolygon *> *)polygons __attribute__((objc_designated_initializer));
/// The polygons.
@property (readonly, copy, nonatomic) NSArray<MKPolygon *> * _Nonnull polygons;
@end

#ifdef __cplusplus
}
#endif
