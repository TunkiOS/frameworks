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

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(5.0, 100000), macos(10.8, 100000))
@interface CLPlacemark : NSObject <NSCopying, NSSecureCoding> {
@private
    CLPlacemarkInternal *_internal;
}
- (nonnull instancetype)init API_UNAVAILABLE(ios, macos, tvos, watchos);
+ (nonnull instancetype)new API_UNAVAILABLE(ios, macos, tvos, watchos);
- (nonnull instancetype)initWithPlacemark:(nonnull CLPlacemark *)placemark;
@property (readonly, copy, nonatomic, nullable) CLLocation *location;
@property (readonly, copy, nonatomic, nullable) CLRegion *region API_UNAVAILABLE(visionos);
@property (readonly, copy, nonatomic, nullable) NSTimeZone *timeZone API_AVAILABLE(macos(10.11));
@property (readonly, copy, nonatomic, nullable) NSDictionary *addressDictionary API_DEPRECATED("No longer supported.", ios(5.0, 11.0), macos(10.8, 10.13), watchos(1.0, 4.0)) API_UNAVAILABLE(visionos);
@property (readonly, copy, nonatomic, nullable) NSString *name;
@property (readonly, copy, nonatomic, nullable) NSString *thoroughfare;
@property (readonly, copy, nonatomic, nullable) NSString *subThoroughfare;
@property (readonly, copy, nonatomic, nullable) NSString *locality;
@property (readonly, copy, nonatomic, nullable) NSString *subLocality;
@property (readonly, copy, nonatomic, nullable) NSString *administrativeArea;
@property (readonly, copy, nonatomic, nullable) NSString *subAdministrativeArea;
@property (readonly, copy, nonatomic, nullable) NSString *postalCode;
@property (readonly, copy, nonatomic, nullable) NSString *ISOcountryCode;
@property (readonly, copy, nonatomic, nullable) NSString *country;
@property (readonly, copy, nonatomic, nullable) NSString *inlandWater;
@property (readonly, copy, nonatomic, nullable) NSString *ocean;
@property (readonly, copy, nonatomic, nullable) NSArray<NSString *> *areasOfInterest;
@end

@interface CLPlacemark(ContactsAdditions)
@property (readonly, nonatomic, nullable) CNPostalAddress *postalAddress API_DEPRECATED("No longer supported.", ios(11.0, 100000.0), macos(10.13, 100000.0), watchos(4.0, 100000.0)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
