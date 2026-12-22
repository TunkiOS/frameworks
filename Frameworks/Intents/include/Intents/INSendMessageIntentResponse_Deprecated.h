#pragma once
#include <os/availability.h>
#import <Intents/INSendMessageIntentResponse.h>

@interface INSendMessageIntentResponse(Deprecated)
@property (readwrite, copy, atomic, nullable) INMessage *sentMessage API_DEPRECATED("No longer supported.", ios(10.3, 16.0), watchos(3.2, 9.0)) API_UNAVAILABLE(macos, tvos);
@end
