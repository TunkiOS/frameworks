#pragma once
#include <os/availability.h>
#import <Contacts/CNPostalAddress.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNMutablePostalAddress : CNPostalAddress
@property (copy, atomic) NSString * _Nonnull street;
@property (copy, atomic) NSString *subLocality API_AVAILABLE(macos(10.12.4));
@property (copy, atomic) NSString * _Nonnull city;
@property (copy, atomic) NSString *subAdministrativeArea API_AVAILABLE(macos(10.12.4));
@property (copy, atomic) NSString * _Nonnull state;
@property (copy, atomic) NSString * _Nonnull postalCode;
@property (copy, atomic) NSString * _Nonnull country;
@property (copy, atomic) NSString * _Nonnull ISOCountryCode;
@end

#ifdef __cplusplus
}
#endif
