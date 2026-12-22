#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKShape.h>
#import <MapKit/MKGeometry.h>
#import <MapKit/MKTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2), watchos(1.0))
@interface MKMultiPoint : MKShape
- (nonnull MKMapPoint *)points __attribute__((objc_returns_inner_pointer));
@property (readonly, nonatomic) NSUInteger pointCount;
- (void)getCoordinates:(nonnull CLLocationCoordinate2D *)coords range:(NSRange)range;
- (CGFloat)locationAtPointIndex:(NSUInteger)index API_AVAILABLE(ios(14.0), tvos(14.0), macos(11.0), watchos(7.0));
- (nonnull NSArray<NSNumber *> *)locationsAtPointIndexes:(nonnull NSIndexSet *)indexes __attribute__((swift_private)) API_AVAILABLE(ios(14.0), tvos(14.0), macos(11.0), watchos(7.0));
@end

#ifdef __cplusplus
}
#endif
