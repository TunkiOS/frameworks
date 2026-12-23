#pragma once
#include <os/availability.h>
#import <Intents/INCallRecordType.h>
#import <Intents/INSearchCallHistoryIntent.h>

/// Older ways to make a request to search call history.
@interface INSearchCallHistoryIntent(Deprecated)
/// Makes one from the given parts.
- (nonnull instancetype)initWithCallType:(INCallRecordType)callType dateCreated:(nullable INDateComponentsRange *)dateCreated recipient:(nullable INPerson *)recipient callCapabilities:(INCallCapabilityOptions)callCapabilities API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
/// The call type.
@property (readonly, assign, atomic) INCallRecordType callType API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
@end
