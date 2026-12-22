#pragma once
#include <os/availability.h>
#import <Intents/INStartAudioCallIntent.h>

@interface INStartAudioCallIntent(Deprecated)
- (nonnull instancetype)initWithContacts:(nullable NSArray<INPerson *> *)contacts API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
@end
