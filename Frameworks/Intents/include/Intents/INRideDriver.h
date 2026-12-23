#pragma once
#include <os/availability.h>
#import <Intents/INPerson.h>

@class INImage;
@class INPersonHandle;

#ifdef __cplusplus
extern "C" {
#endif

/// Who drives.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INRideDriver : INPerson <NSCopying, NSSecureCoding>
/// The rating.
@property (readonly, copy, atomic, nullable) NSString *rating;
/// The phone number.
@property (readonly, copy, atomic, nullable) NSString *phoneNumber;
/// Makes one from the given parts.
- (nonnull instancetype)initWithPhoneNumber:(nonnull NSString *)phoneNumber nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image rating:(nullable NSString *)rating __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(10.2), watchos(3.2));
@end

#ifdef __cplusplus
}
#endif
