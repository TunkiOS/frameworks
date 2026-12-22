#pragma once
#include <os/availability.h>
#import <Intents/INCallRecordType.h>
#import <Intents/INSearchCallHistoryIntent.h>

@interface INSearchCallHistoryIntent(Deprecated)
- (nonnull instancetype)initWithCallType:(INCallRecordType)callType dateCreated:(nullable INDateComponentsRange *)dateCreated recipient:(nullable INPerson *)recipient callCapabilities:(INCallCapabilityOptions)callCapabilities API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
@property (readonly, assign, atomic) INCallRecordType callType API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
@end
