#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLLocation.h>
#import <CoreLocation/CLAvailability.h>

@class CLRegion;
@class CLPlacemark;
@class CLGeocoderInternal;
@class CNPostalAddress;
typedef void (^CLGeocodeCompletionHandler)(NSArray<CLPlacemark *> * _Nullable __strong, NSError * _Nullable);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(5.0, 26.0), macos(10.8, 26.0))
@interface CLGeocoder : NSObject {
@private
    CLGeocoderInternal *_internal;
}
@property (readonly, getter=isGeocoding, nonatomic) BOOL geocoding;
- (void)reverseGeocodeLocation:(nonnull CLLocation *)location completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler API_DEPRECATED("No longer supported.", ios(5.0, 26.0), macos(10.8, 26.0));
- (void)reverseGeocodeLocation:(nonnull CLLocation *)location preferredLocale:(nullable NSLocale *)locale completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler API_DEPRECATED("No longer supported.", ios(11.0, 26.0), macos(10.13, 26.0), watchos(4.0, 26.0), tvos(11.0, 26.0));
- (void)geocodeAddressDictionary:(nonnull NSDictionary *)addressDictionary completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler API_DEPRECATED("No longer supported.", macos(10.8, 10.13), ios(5.0, 11.0), watchos(1.0, 4.0)) API_UNAVAILABLE(visionos);
- (void)geocodeAddressString:(nonnull NSString *)addressString inRegion:(nullable CLRegion *)region completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler API_UNAVAILABLE(visionos);
- (void)geocodeAddressString:(nonnull NSString *)addressString inRegion:(nullable CLRegion *)region preferredLocale:(nullable NSLocale *)locale completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler API_DEPRECATED("No longer supported.", macos(10.13, 26.0), ios(11.0, 26.0), watchos(4.0, 26.0), tvos(11.0, 26.0)) API_UNAVAILABLE(visionos);
- (void)geocodeAddressString:(nonnull NSString *)addressString inRegionCenteredAt:(CLLocationCoordinate2D)centroid inRegionRadius:(CLLocationDistance)radius preferredLocale:(nullable NSLocale *)locale completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler API_DEPRECATED("No longer supported.", visionos(1.0, 26.0)) API_UNAVAILABLE(ios, macos, tvos, watchos);
- (void)geocodeAddressString:(nonnull NSString *)addressString completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler API_DEPRECATED("No longer supported.", ios(5.0, 26.0), macos(10.8, 26.0));
- (void)cancelGeocode API_DEPRECATED("No longer supported.", ios(5.0, 26.0), macos(10.8, 26.0));
@end

@interface CLGeocoder(ContactsAdditions)
- (void)geocodePostalAddress:(nonnull CNPostalAddress *)postalAddress completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler API_DEPRECATED("No longer supported.", ios(11.0, 26.0), macos(10.13, 26.0), watchos(4.0, 26.0)) API_UNAVAILABLE(tvos);
- (void)geocodePostalAddress:(nonnull CNPostalAddress *)postalAddress preferredLocale:(nullable NSLocale *)locale completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler API_DEPRECATED("No longer supported.", macos(10.13, 26.0), ios(11.0, 26.0), watchos(4.0, 26.0)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
