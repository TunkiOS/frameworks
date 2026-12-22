#pragma once
#include <os/availability.h>
#import <MapKit/MKGeometry.h>
#import <MapKit/MKPointOfInterestFilter.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CLLocationDistance MKPointsOfInterestRequestMaxRadius API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0))
@interface MKLocalPointsOfInterestRequest : NSObject <NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCenterCoordinate:(CLLocationCoordinate2D)coordinate radius:(CLLocationDistance)radius __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCoordinateRegion:(MKCoordinateRegion)region __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
@property (readonly, nonatomic) CLLocationDistance radius;
@property (readonly, nonatomic) MKCoordinateRegion region;
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter;
@end

#ifdef __cplusplus
}
#endif
