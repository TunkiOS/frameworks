#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>
#import <MapKit/MKTypes.h>
#import <MapKit/MKMapView.h>

@class MKPointOfInterestFilter;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKMapSnapshotOptions : NSObject <NSCopying>
@property (copy, nonatomic) MKMapConfiguration * _Nonnull preferredConfiguration API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) MKMapCamera * _Nonnull camera;
@property (assign, nonatomic) MKMapRect mapRect;
@property (assign, nonatomic) MKCoordinateRegion region;
@property (assign, nonatomic) MKMapType mapType API_DEPRECATED("No longer supported.", ios(7.0, 100000.0), macos(10.9, 100000.0), tvos(9.2, 100000.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter API_DEPRECATED("No longer supported.", ios(13.0, 100000.0), macos(10.15, 100000.0), tvos(13.0, 100000.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL showsPointsOfInterest API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.9, 10.15), tvos(9.2, 13.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL showsBuildings API_DEPRECATED("No longer supported.", ios(7.0, 100000.0), macos(10.9, 100000.0), tvos(9.2, 100000.0)) API_UNAVAILABLE(watchos);
@property (assign, nonatomic) NSSize size;
@property (nonatomic, strong, nullable) NSAppearance *appearance API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
