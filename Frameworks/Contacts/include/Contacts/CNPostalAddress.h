#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/ContactsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNPostalAddress : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>
@property (readonly, copy, atomic) NSString * _Nonnull street;
@property (readonly, copy, atomic) NSString *subLocality API_AVAILABLE(macos(10.12.4));
@property (readonly, copy, atomic) NSString * _Nonnull city;
@property (readonly, copy, atomic) NSString *subAdministrativeArea API_AVAILABLE(macos(10.12.4));
@property (readonly, copy, atomic) NSString * _Nonnull state;
@property (readonly, copy, atomic) NSString * _Nonnull postalCode;
@property (readonly, copy, atomic) NSString * _Nonnull country;
@property (readonly, copy, atomic) NSString * _Nonnull ISOCountryCode;
+ (nonnull NSString *)localizedStringForKey:(nonnull NSString *)key;
@end

__attribute__((visibility("default"))) extern NSString *const CNPostalAddressStreetKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNPostalAddressSubLocalityKey API_AVAILABLE(macos(10.12.4));
__attribute__((visibility("default"))) extern NSString *const CNPostalAddressCityKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNPostalAddressSubAdministrativeAreaKey API_AVAILABLE(macos(10.12.4));
__attribute__((visibility("default"))) extern NSString *const CNPostalAddressStateKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNPostalAddressPostalCodeKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNPostalAddressCountryKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNPostalAddressISOCountryCodeKey API_AVAILABLE(macos(10.11));

#ifdef __cplusplus
}
#endif
