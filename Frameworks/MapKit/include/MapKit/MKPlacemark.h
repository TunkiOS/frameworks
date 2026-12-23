#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKAnnotation.h>
#import <CoreLocation/CLLocation.h>
#import <CoreLocation/CLPlacemark.h>

@class CNPostalAddress;

#ifdef __cplusplus
extern "C" {
#endif

/// A place and its address, the older way.
API_DEPRECATED("No longer supported.", ios(3.0, 26.0), visionos(1.0, 26.0), tvos(9.2, 26.0), macos(10.9, 26.0), watchos(2.0, 26.0))
@interface MKPlacemark : CLPlacemark <MKAnnotation>
/// Makes one without an address.
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
/// Makes one with an address by the names of its parts.
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate addressDictionary:(nullable NSDictionary<NSString *,id> *)addressDictionary;
/// Makes one with an address of a contact.
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate postalAddress:(nonnull CNPostalAddress *)postalAddress API_AVAILABLE(ios(10.0), macos(10.12), watchos(3.0)) API_UNAVAILABLE(tvos);
/// The country as a code of two letters.
@property (readonly, nonatomic, nullable) NSString *countryCode;
@end

#ifdef __cplusplus
}
#endif
