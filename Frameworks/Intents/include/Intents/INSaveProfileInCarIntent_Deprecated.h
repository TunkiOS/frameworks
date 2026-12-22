#pragma once
#include <os/availability.h>
#import <Intents/INSaveProfileInCarIntent.h>

@interface INSaveProfileInCarIntent(Deprecated)
- (nonnull instancetype)initWithProfileNumber:(nullable NSNumber *)profileNumber profileLabel:(nullable NSString *)profileLabel API_DEPRECATED("No longer supported.", ios(10.0, 10.2)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSString *profileLabel API_DEPRECATED("No longer supported.", ios(10.0, 10.2)) API_UNAVAILABLE(watchos);
@end
