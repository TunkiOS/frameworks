#pragma once
#include <os/availability.h>
#import <Intents/INPerson.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Who reserves a table.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurantGuest : INPerson
/// Makes one from the given parts.
- (nonnull instancetype)initWithNameComponents:(nullable NSPersonNameComponents *)nameComponents phoneNumber:(nullable NSString *)phoneNumber emailAddress:(nullable NSString *)emailAddress __attribute__((objc_designated_initializer));
/// The phone number.
@property (copy, atomic, nullable) NSString *phoneNumber;
/// The email address.
@property (copy, atomic, nullable) NSString *emailAddress;
@end

#ifdef __cplusplus
}
#endif
