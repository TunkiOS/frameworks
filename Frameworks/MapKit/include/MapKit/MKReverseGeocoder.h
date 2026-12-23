#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLLocation.h>
#import <MapKit/MKTypes.h>
#import <MapKit/MKFoundation.h>

#if !TARGET_OS_OSX
#import <MapKit/MKPlacemark.h>

@protocol MKReverseGeocoderDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// Finds the address of a place, before Core Location did.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 5.0)) API_UNAVAILABLE(tvos, watchos)
@interface MKReverseGeocoder : NSObject
/// Makes a geocoder for a place.
- (instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate API_DEPRECATED("No longer supported.", ios(3.0, 5.0));
/// Starts to look for the address.
- (void)start API_DEPRECATED("No longer supported.", ios(3.0, 5.0));
/// Stops. The delegate hears nothing more.
- (void)cancel API_DEPRECATED("No longer supported.", ios(3.0, 5.0));
/// Hears about the address or the error.
@property (nonatomic, weak) id<MKReverseGeocoderDelegate> delegate API_DEPRECATED("No longer supported.", ios(3.0, 5.0));
/// The place.
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate API_DEPRECATED("No longer supported.", ios(3.0, 5.0));
/// The address, once it is found.
@property (readonly, nonatomic) MKPlacemark *placemark API_DEPRECATED("No longer supported.", ios(3.2, 5.0));
/// Whether it is looking.
@property (readonly, getter=isQuerying, nonatomic) BOOL querying API_DEPRECATED("No longer supported.", ios(3.0, 5.0));
@end

/// Hears what a geocoder found.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 5.0)) API_UNAVAILABLE(tvos, watchos)
@protocol MKReverseGeocoderDelegate <NSObject>
/// Tells that the address was found.
- (void)reverseGeocoder:(MKReverseGeocoder *)geocoder didFindPlacemark:(MKPlacemark *)placemark API_DEPRECATED("No longer supported.", ios(3.0, 5.0));
/// Tells that no address was found, and why.
- (void)reverseGeocoder:(MKReverseGeocoder *)geocoder didFailWithError:(NSError *)error API_DEPRECATED("No longer supported.", ios(3.0, 5.0));
@end

#ifdef __cplusplus
}
#endif
#endif
