#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKMultiPoint.h>
#import <MapKit/MKOverlay.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2), watchos(1.0))
@interface MKPolygon : MKMultiPoint <MKOverlay>
+ (nonnull instancetype)polygonWithPoints:(nonnull const MKMapPoint *)points count:(NSUInteger)count;
+ (nonnull instancetype)polygonWithPoints:(nonnull const MKMapPoint *)points count:(NSUInteger)count interiorPolygons:(nullable NSArray<MKPolygon *> *)interiorPolygons;
+ (nonnull instancetype)polygonWithCoordinates:(nonnull const CLLocationCoordinate2D *)coords count:(NSUInteger)count;
+ (nonnull instancetype)polygonWithCoordinates:(nonnull const CLLocationCoordinate2D *)coords count:(NSUInteger)count interiorPolygons:(nullable NSArray<MKPolygon *> *)interiorPolygons;
@property (readonly, atomic, nullable) NSArray<MKPolygon *> *interiorPolygons;
@end

#ifdef __cplusplus
}
#endif
