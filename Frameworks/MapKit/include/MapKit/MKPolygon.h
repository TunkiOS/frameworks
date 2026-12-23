#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKMultiPoint.h>
#import <MapKit/MKOverlay.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A polygon on the map, which can have holes.
API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2), watchos(1.0))
@interface MKPolygon : MKMultiPoint <MKOverlay>
/// Makes one from points of the map.
+ (nonnull instancetype)polygonWithPoints:(nonnull const MKMapPoint *)points count:(NSUInteger)count;
/// Makes one from points of the map, with holes.
+ (nonnull instancetype)polygonWithPoints:(nonnull const MKMapPoint *)points count:(NSUInteger)count interiorPolygons:(nullable NSArray<MKPolygon *> *)interiorPolygons;
/// Makes one from places.
+ (nonnull instancetype)polygonWithCoordinates:(nonnull const CLLocationCoordinate2D *)coords count:(NSUInteger)count;
/// Makes one from places, with holes.
+ (nonnull instancetype)polygonWithCoordinates:(nonnull const CLLocationCoordinate2D *)coords count:(NSUInteger)count interiorPolygons:(nullable NSArray<MKPolygon *> *)interiorPolygons;
/// The holes.
@property (readonly, atomic, nullable) NSArray<MKPolygon *> *interiorPolygons;
@end

#ifdef __cplusplus
}
#endif
