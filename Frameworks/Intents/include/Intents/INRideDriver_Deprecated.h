#pragma once
#include <os/availability.h>
#import <Intents/INRideDriver.h>

@interface INRideDriver(Deprecated)
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image rating:(nullable NSString *)rating phoneNumber:(nullable NSString *)phoneNumber API_DEPRECATED("No longer supported.", ios(10.0, 10.2));
- (nonnull instancetype)initWithHandle:(nonnull NSString *)handle displayName:(nullable NSString *)displayName image:(nullable INImage *)image rating:(nullable NSString *)rating phoneNumber:(nullable NSString *)phoneNumber API_DEPRECATED("No longer supported.", ios(10.0, 10.0));
- (nonnull instancetype)initWithHandle:(nonnull NSString *)handle nameComponents:(nonnull NSPersonNameComponents *)nameComponents image:(nullable INImage *)image rating:(nullable NSString *)rating phoneNumber:(nullable NSString *)phoneNumber API_DEPRECATED("No longer supported.", ios(10.0, 10.0));
@end
