#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKShape.h>
#import <MapKit/MKGeometry.h>
#import <MapKit/MKTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A shape of several points.
API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2), watchos(1.0))
@interface MKMultiPoint : MKShape
/// The points.
- (nonnull MKMapPoint *)points __attribute__((objc_returns_inner_pointer));
/// How many there are.
@property (readonly, nonatomic) NSUInteger pointCount;
/// Gives the places of some points.
- (void)getCoordinates:(nonnull CLLocationCoordinate2D *)coords range:(NSRange)range;
/// How far along a point is, from 0 to 1.
- (CGFloat)locationAtPointIndex:(NSUInteger)index API_AVAILABLE(ios(14.0), tvos(14.0), macos(11.0), watchos(7.0));
/// How far along some points are, from 0 to 1.
- (nonnull NSArray<NSNumber *> *)locationsAtPointIndexes:(nonnull NSIndexSet *)indexes __attribute__((swift_private)) API_AVAILABLE(ios(14.0), tvos(14.0), macos(11.0), watchos(7.0));
@end

#ifdef __cplusplus
}
#endif
