#pragma once
#include <os/availability.h>
#import <Intents/INStartCallIntent.h>

/// Older ways to make a request to start call.
@interface INStartCallIntent(Deprecated)
/// Makes one from the given parts.
- (nonnull instancetype)initWithAudioRoute:(INCallAudioRoute)audioRoute destinationType:(INCallDestinationType)destinationType contacts:(nullable NSArray<INPerson *> *)contacts recordTypeForRedialing:(INCallRecordType)recordTypeForRedialing callCapability:(INCallCapability)callCapability API_DEPRECATED("No longer supported.", ios(13.0, 14.0), watchos(6.0, 7.0)) API_UNAVAILABLE(macos);
/// The record type for redialing.
@property (readonly, assign, atomic) INCallRecordType recordTypeForRedialing API_DEPRECATED("No longer supported.", ios(13.0, 14.0), watchos(6.0, 7.0)) API_UNAVAILABLE(macos);
@end
