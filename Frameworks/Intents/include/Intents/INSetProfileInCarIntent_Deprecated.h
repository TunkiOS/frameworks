#pragma once
#include <os/availability.h>
#import <Intents/INSetProfileInCarIntent.h>

@interface INSetProfileInCarIntent(Deprecated)
- (nonnull instancetype)initWithProfileNumber:(nullable NSNumber *)profileNumber profileLabel:(nullable NSString *)profileLabel defaultProfile:(nullable NSNumber *)defaultProfile API_DEPRECATED("No longer supported.", ios(10.0, 10.2)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
- (nonnull instancetype)initWithProfileNumber:(nullable NSNumber *)profileNumber profileName:(nullable NSString *)profileName defaultProfile:(nullable NSNumber *)defaultProfile API_DEPRECATED("No longer supported.", ios(10.2, 12.0)) __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSString *profileLabel API_DEPRECATED("No longer supported.", ios(10.0, 10.2)) API_UNAVAILABLE(watchos);
@end
