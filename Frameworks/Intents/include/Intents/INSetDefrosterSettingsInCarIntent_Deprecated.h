#pragma once
#include <os/availability.h>
#import <Intents/INSetDefrosterSettingsInCarIntent.h>

@interface INSetDefrosterSettingsInCarIntent(Deprecated)
- (nonnull instancetype)initWithEnable:(nullable NSNumber *)enable defroster:(INCarDefroster)defroster API_DEPRECATED("No longer supported.", ios(10.0, 12.0)) __attribute__((swift_private));
@end
