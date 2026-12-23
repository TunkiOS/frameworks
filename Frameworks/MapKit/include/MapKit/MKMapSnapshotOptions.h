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

/// What an image of a map shows.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKMapSnapshotOptions : NSObject <NSCopying>
/// What the map looks like.
@property (copy, nonatomic) MKMapConfiguration * _Nonnull preferredConfiguration API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
/// Where it is looked at from.
@property (copy, nonatomic) MKMapCamera * _Nonnull camera;
/// The rectangle to show.
@property (assign, nonatomic) MKMapRect mapRect;
/// The region to show.
@property (assign, nonatomic) MKCoordinateRegion region;
/// What the map looks like, the older way.
@property (assign, nonatomic) MKMapType mapType API_DEPRECATED("No longer supported.", ios(7.0, 100000.0), macos(10.9, 100000.0), tvos(9.2, 100000.0)) API_UNAVAILABLE(watchos);
/// Which points of interest to show or find, or nil for all.
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter API_DEPRECATED("No longer supported.", ios(13.0, 100000.0), macos(10.15, 100000.0), tvos(13.0, 100000.0)) API_UNAVAILABLE(watchos);
/// Whether points of interest are shown.
@property (nonatomic) BOOL showsPointsOfInterest API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.9, 10.15), tvos(9.2, 13.0)) API_UNAVAILABLE(watchos);
/// Whether buildings are shown.
@property (nonatomic) BOOL showsBuildings API_DEPRECATED("No longer supported.", ios(7.0, 100000.0), macos(10.9, 100000.0), tvos(9.2, 100000.0)) API_UNAVAILABLE(watchos);
/// How large the image is.
@property (assign, nonatomic) CGSize size;
#if TARGET_OS_OSX
/// Whether it is light or dark.
@property (nonatomic, strong, nullable) NSAppearance *appearance API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, tvos, watchos);
#else
/// How many pixels a point of the picture has: at first, as many as the screen has.
@property (assign, nonatomic) CGFloat scale API_DEPRECATED("No longer supported.", ios(7.0, 100000.0), tvos(9.2, 100000.0));
/// The traits to make the picture with.
@property (copy, nonatomic) UITraitCollection *traitCollection API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, watchos);
#endif
@end

#ifdef __cplusplus
}
#endif
