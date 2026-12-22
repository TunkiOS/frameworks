#pragma once
#include <os/availability.h>
#import <MapKit/MKGeometry.h>
#import <MapKit/MKPointOfInterestFilter.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The largest circle to look in, in meters.
__attribute__((visibility("default"))) extern const CLLocationDistance MKPointsOfInterestRequestMaxRadius API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));

/// Which points of interest to find.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0))
@interface MKLocalPointsOfInterestRequest : NSObject <NSCopying>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Those in a circle.
- (nonnull instancetype)initWithCenterCoordinate:(CLLocationCoordinate2D)coordinate radius:(CLLocationDistance)radius __attribute__((objc_designated_initializer));
/// Those in a region.
- (nonnull instancetype)initWithCoordinateRegion:(MKCoordinateRegion)region __attribute__((objc_designated_initializer));
/// The middle.
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
/// The radius in meters.
@property (readonly, nonatomic) CLLocationDistance radius;
/// The region.
@property (readonly, nonatomic) MKCoordinateRegion region;
/// Which points of interest to show or find, or nil for all.
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter;
@end

#ifdef __cplusplus
}
#endif
