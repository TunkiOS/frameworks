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

/// Whether to use some kind of road.
enum MKDirectionsRoutePreference : NSInteger {
    /// It doesn't matter.
    MKDirectionsRoutePreferenceAny = 0,
    /// Rather not.
    MKDirectionsRoutePreferenceAvoid
};

/// From where to where to go, and how.
API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.2), watchos(1.0))
@interface MKDirectionsRequest : NSObject
/// From where.
@property (nonatomic, strong, nullable) MKMapItem *source;
/// To where.
@property (nonatomic, strong, nullable) MKMapItem *destination;
@end

/// How to go.
@interface MKDirectionsRequest(MKRequestOptions)
/// By what.
@property (nonatomic) MKDirectionsTransportType transportType API_AVAILABLE(ios(7.0), macos(10.9));
/// Whether to find more than one way.
@property (nonatomic) BOOL requestsAlternateRoutes API_AVAILABLE(ios(7.0), macos(10.9));
/// When to leave.
@property (copy, nonatomic, nullable) NSDate *departureDate API_AVAILABLE(ios(7.0), macos(10.9));
/// When to be there.
@property (copy, nonatomic, nullable) NSDate *arrivalDate API_AVAILABLE(ios(7.0), macos(10.9));
/// Whether to use roads that cost money.
@property (nonatomic) MKDirectionsRoutePreference tollPreference API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
/// Whether to use highways.
@property (nonatomic) MKDirectionsRoutePreference highwayPreference API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
@end

/// Requests from other programs.
@interface MKDirectionsRequest(MKDirectionsURL)
/// Reads a request that another program sent.
- (nonnull instancetype)initWithContentsOfURL:(nonnull NSURL *)url API_AVAILABLE(ios(6.0), macos(10.9));
/// Whether a URL has a request in it.
+ (BOOL)isDirectionsRequestURL:(nonnull NSURL *)url API_AVAILABLE(ios(6.0), macos(10.9));
@end

#ifdef __cplusplus
}
#endif
