#pragma once
#include <os/availability.h>
#import <Intents/INSetProfileInCarIntent.h>

/// Older ways to make a request to set profile in car.
@interface INSetProfileInCarIntent(Deprecated)
/// Makes one from the given parts.
- (nonnull instancetype)initWithProfileNumber:(nullable NSNumber *)profileNumber profileLabel:(nullable NSString *)profileLabel defaultProfile:(nullable NSNumber *)defaultProfile API_DEPRECATED("No longer supported.", ios(10.0, 10.2)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
/// Makes one from the given parts.
- (nonnull instancetype)initWithProfileNumber:(nullable NSNumber *)profileNumber profileName:(nullable NSString *)profileName defaultProfile:(nullable NSNumber *)defaultProfile API_DEPRECATED("No longer supported.", ios(10.2, 12.0)) __attribute__((swift_private));
/// The profile label.
@property (readonly, copy, atomic, nullable) NSString *profileLabel API_DEPRECATED("No longer supported.", ios(10.0, 10.2)) API_UNAVAILABLE(watchos);
@end
