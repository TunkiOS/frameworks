#pragma once
#include <os/availability.h>
#import <Intents/INPerson.h>
#import <Intents/INSpeakable.h>

@interface INPerson(SiriAdditions) <INSpeakable>
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *siriMatches API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
@property (readonly, assign, atomic) BOOL isMe API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos);
@end
