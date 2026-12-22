#pragma once
#include <os/availability.h>
#import <Intents/INPerson.h>

@class INImage;
@class INPersonHandle;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INRideDriver : INPerson <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic, nullable) NSString *rating;
@property (readonly, copy, atomic, nullable) NSString *phoneNumber;
- (nonnull instancetype)initWithPhoneNumber:(nonnull NSString *)phoneNumber nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image rating:(nullable NSString *)rating __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(10.2), watchos(3.2));
@end

#ifdef __cplusplus
}
#endif
