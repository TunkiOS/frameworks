#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>

@class CLLocation;
@class CLRegion;
@class CLPlacemarkInternal;
@class CNPostalAddress;

#ifdef __cplusplus
extern "C" {
#endif

/// A place and its address.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(5.0, 100000), macos(10.8, 100000))
@interface CLPlacemark : NSObject <NSCopying, NSSecureCoding> {
@private
    CLPlacemarkInternal *_internal;
}
/// Not for programs.
- (nonnull instancetype)init API_UNAVAILABLE(ios, macos, tvos, watchos);
/// Not for programs.
+ (nonnull instancetype)new API_UNAVAILABLE(ios, macos, tvos, watchos);
/// Makes one of another.
- (nonnull instancetype)initWithPlacemark:(nonnull CLPlacemark *)placemark;
/// Where it is.
@property (readonly, copy, nonatomic, nullable) CLLocation *location;
/// The region around it.
@property (readonly, copy, nonatomic, nullable) CLRegion *region API_UNAVAILABLE(visionos);
/// The time zone there.
@property (readonly, copy, nonatomic, nullable) NSTimeZone *timeZone API_AVAILABLE(macos(10.11));
/// The address by the names of its parts.
@property (readonly, copy, nonatomic, nullable) NSDictionary *addressDictionary API_DEPRECATED("No longer supported.", ios(5.0, 11.0), macos(10.8, 10.13), watchos(1.0, 4.0)) API_UNAVAILABLE(visionos);
/// Its name.
@property (readonly, copy, nonatomic, nullable) NSString *name;
/// The street.
@property (readonly, copy, nonatomic, nullable) NSString *thoroughfare;
/// The number of the house.
@property (readonly, copy, nonatomic, nullable) NSString *subThoroughfare;
/// The city.
@property (readonly, copy, nonatomic, nullable) NSString *locality;
/// The part of the city.
@property (readonly, copy, nonatomic, nullable) NSString *subLocality;
/// The state or province.
@property (readonly, copy, nonatomic, nullable) NSString *administrativeArea;
/// The county.
@property (readonly, copy, nonatomic, nullable) NSString *subAdministrativeArea;
/// The postal code.
@property (readonly, copy, nonatomic, nullable) NSString *postalCode;
/// The country as a code of two letters.
@property (readonly, copy, nonatomic, nullable) NSString *ISOcountryCode;
/// The country.
@property (readonly, copy, nonatomic, nullable) NSString *country;
/// The lake or river.
@property (readonly, copy, nonatomic, nullable) NSString *inlandWater;
/// The ocean.
@property (readonly, copy, nonatomic, nullable) NSString *ocean;
/// What is worth seeing there.
@property (readonly, copy, nonatomic, nullable) NSArray<NSString *> *areasOfInterest;
@end

/// Addresses of contacts.
@interface CLPlacemark(ContactsAdditions)
/// The address.
@property (readonly, nonatomic, nullable) CNPostalAddress *postalAddress API_DEPRECATED("No longer supported.", ios(11.0, 100000.0), macos(10.13, 100000.0), watchos(4.0, 100000.0)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
