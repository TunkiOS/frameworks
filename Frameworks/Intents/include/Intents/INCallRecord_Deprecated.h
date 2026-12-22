#pragma once
#include <os/availability.h>
#import <Intents/INCallRecord.h>

@interface INCallRecord(Deprecated)
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier dateCreated:(nullable NSDate *)dateCreated caller:(nullable INPerson *)caller callRecordType:(INCallRecordType)callRecordType callCapability:(INCallCapability)callCapability callDuration:(nullable NSNumber *)callDuration unseen:(nullable NSNumber *)unseen __attribute__((swift_private)) API_DEPRECATED("No longer supported.", ios(11.0, 14.5), watchos(4.0, 7.3), macos(10.13, 11.3));
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier dateCreated:(nullable NSDate *)dateCreated caller:(nullable INPerson *)caller callRecordType:(INCallRecordType)callRecordType callCapability:(INCallCapability)callCapability callDuration:(nullable NSNumber *)callDuration unseen:(nullable NSNumber *)unseen numberOfCalls:(nullable NSNumber *)numberOfCalls __attribute__((swift_private)) API_DEPRECATED("No longer supported.", ios(13.0, 14.5), watchos(6.0, 7.3), macos(10.15, 11.3));
@property (readonly, copy, atomic, nullable) INPerson *caller API_DEPRECATED("No longer supported.", ios(11.0, 14.5), macos(12.0, 12.0), watchos(4.0, 7.3));
@end
