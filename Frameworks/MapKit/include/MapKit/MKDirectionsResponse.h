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

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKDirectionsResponse : NSObject
@property (readonly, nonatomic) MKMapItem * _Nonnull source;
@property (readonly, nonatomic) MKMapItem * _Nonnull destination;
@property (readonly, nonatomic) NSArray<MKRoute *> * _Nonnull routes;
@end

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKRoute : NSObject
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull advisoryNotices;
@property (readonly, nonatomic) CLLocationDistance distance;
@property (readonly, nonatomic) NSTimeInterval expectedTravelTime;
@property (readonly, nonatomic) MKDirectionsTransportType transportType;
@property (readonly, nonatomic) MKPolyline * _Nonnull polyline;
@property (readonly, nonatomic) NSArray<MKRouteStep *> * _Nonnull steps;
@property (readonly, nonatomic) BOOL hasTolls API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
@property (readonly, nonatomic) BOOL hasHighways API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
@end

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKRouteStep : NSObject
@property (readonly, nonatomic) NSString * _Nonnull instructions;
@property (readonly, nonatomic, nullable) NSString *notice;
@property (readonly, nonatomic) MKPolyline * _Nonnull polyline;
@property (readonly, nonatomic) CLLocationDistance distance;
@property (readonly, nonatomic) MKDirectionsTransportType transportType;
@end

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKETAResponse : NSObject
@property (readonly, nonatomic) MKMapItem * _Nonnull source;
@property (readonly, nonatomic) MKMapItem * _Nonnull destination;
@property (readonly, nonatomic) NSTimeInterval expectedTravelTime;
@property (readonly, nonatomic) CLLocationDistance distance API_AVAILABLE(macos(10.11));
@property (readonly, nonatomic) NSDate *expectedArrivalDate API_AVAILABLE(macos(10.11));
@property (readonly, nonatomic) NSDate *expectedDepartureDate API_AVAILABLE(macos(10.11));
@property (readonly, nonatomic) MKDirectionsTransportType transportType API_AVAILABLE(macos(10.11));
@end

#ifdef __cplusplus
}
#endif
