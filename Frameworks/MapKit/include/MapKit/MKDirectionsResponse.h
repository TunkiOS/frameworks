#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKDirectionsTypes.h>
#import <CoreLocation/CoreLocation.h>

@class MKMapItem;
@class MKPolyline;
@class MKRoute;
@class MKRouteStep;

#ifdef __cplusplus
extern "C" {
#endif

/// The ways that were found.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKDirectionsResponse : NSObject
/// From where.
@property (readonly, nonatomic) MKMapItem * _Nonnull source;
/// To where.
@property (readonly, nonatomic) MKMapItem * _Nonnull destination;
/// The ways, the best first.
@property (readonly, nonatomic) NSArray<MKRoute *> * _Nonnull routes;
@end

/// A way from one place to another.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKRoute : NSObject
/// Its name.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// What to watch out for.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull advisoryNotices;
/// How many meters it is.
@property (readonly, nonatomic) CLLocationDistance distance;
/// How many seconds it takes.
@property (readonly, nonatomic) NSTimeInterval expectedTravelTime;
/// By what.
@property (readonly, nonatomic) MKDirectionsTransportType transportType;
/// Its line on the map.
@property (readonly, nonatomic) MKPolyline * _Nonnull polyline;
/// Its parts.
@property (readonly, nonatomic) NSArray<MKRouteStep *> * _Nonnull steps;
/// Whether it costs money.
@property (readonly, nonatomic) BOOL hasTolls API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
/// Whether there are highways.
@property (readonly, nonatomic) BOOL hasHighways API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
@end

/// A part of a way.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKRouteStep : NSObject
/// What to do.
@property (readonly, nonatomic) NSString * _Nonnull instructions;
/// What to watch out for.
@property (readonly, nonatomic, nullable) NSString *notice;
/// Its line on the map.
@property (readonly, nonatomic) MKPolyline * _Nonnull polyline;
/// How many meters it is.
@property (readonly, nonatomic) CLLocationDistance distance;
/// By what.
@property (readonly, nonatomic) MKDirectionsTransportType transportType;
@end

/// How long it takes.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKETAResponse : NSObject
/// From where.
@property (readonly, nonatomic) MKMapItem * _Nonnull source;
/// To where.
@property (readonly, nonatomic) MKMapItem * _Nonnull destination;
/// How many seconds.
@property (readonly, nonatomic) NSTimeInterval expectedTravelTime;
/// How many meters it is.
@property (readonly, nonatomic) CLLocationDistance distance API_AVAILABLE(ios(9.0), macos(10.11));
/// When someone is there.
@property (readonly, nonatomic) NSDate *expectedArrivalDate API_AVAILABLE(ios(9.0), macos(10.11));
/// When they leave.
@property (readonly, nonatomic) NSDate *expectedDepartureDate API_AVAILABLE(ios(9.0), macos(10.11));
/// By what.
@property (readonly, nonatomic) MKDirectionsTransportType transportType API_AVAILABLE(ios(9.0), macos(10.11));
@end

#ifdef __cplusplus
}
#endif
