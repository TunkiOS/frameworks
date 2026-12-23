#pragma once
#include <os/availability.h>
#import <Intents/INSendMessageIntentResponse.h>

/// Older ways to make a request to send message.
@interface INSendMessageIntentResponse(Deprecated)
/// The sent message.
@property (readwrite, copy, atomic, nullable) INMessage *sentMessage API_DEPRECATED("No longer supported.", ios(10.3, 16.0), watchos(3.2, 9.0)) API_UNAVAILABLE(macos, tvos);
@end
