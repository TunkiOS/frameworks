#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MapKit/MKMapItem.h>
#import <MapKit/MKDirectionsTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKDirectionsRoutePreference : NSInteger;
typedef enum MKDirectionsRoutePreference MKDirectionsRoutePreference API_AVAILABLE(ios(16.0), tvos(16.0), macos(13.0), watchos(9.0));

enum MKDirectionsRoutePreference : NSInteger {
    MKDirectionsRoutePreferenceAny = 0,
    MKDirectionsRoutePreferenceAvoid
};

API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.2), watchos(1.0))
@interface MKDirectionsRequest : NSObject
@property (nonatomic, strong, nullable) MKMapItem *source;
@property (nonatomic, strong, nullable) MKMapItem *destination;
@end

@interface MKDirectionsRequest(MKRequestOptions)
@property (nonatomic) MKDirectionsTransportType transportType API_AVAILABLE(macos(10.9));
@property (nonatomic) BOOL requestsAlternateRoutes API_AVAILABLE(macos(10.9));
@property (copy, nonatomic, nullable) NSDate *departureDate API_AVAILABLE(macos(10.9));
@property (copy, nonatomic, nullable) NSDate *arrivalDate API_AVAILABLE(macos(10.9));
@property (nonatomic) MKDirectionsRoutePreference tollPreference API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
@property (nonatomic) MKDirectionsRoutePreference highwayPreference API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
@end

@interface MKDirectionsRequest(MKDirectionsURL)
- (nonnull instancetype)initWithContentsOfURL:(nonnull NSURL *)url API_AVAILABLE(macos(10.9));
+ (BOOL)isDirectionsRequestURL:(nonnull NSURL *)url API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
