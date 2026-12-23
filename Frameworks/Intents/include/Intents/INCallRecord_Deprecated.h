#pragma once
#include <os/availability.h>
#import <Intents/INCallRecord.h>

/// Older ways for the call record.
@interface INCallRecord(Deprecated)
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier dateCreated:(nullable NSDate *)dateCreated caller:(nullable INPerson *)caller callRecordType:(INCallRecordType)callRecordType callCapability:(INCallCapability)callCapability callDuration:(nullable NSNumber *)callDuration unseen:(nullable NSNumber *)unseen __attribute__((swift_private)) API_DEPRECATED("No longer supported.", ios(11.0, 14.5), watchos(4.0, 7.3), macos(10.13, 11.3));
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier dateCreated:(nullable NSDate *)dateCreated caller:(nullable INPerson *)caller callRecordType:(INCallRecordType)callRecordType callCapability:(INCallCapability)callCapability callDuration:(nullable NSNumber *)callDuration unseen:(nullable NSNumber *)unseen numberOfCalls:(nullable NSNumber *)numberOfCalls __attribute__((swift_private)) API_DEPRECATED("No longer supported.", ios(13.0, 14.5), watchos(6.0, 7.3), macos(10.15, 11.3));
/// The caller.
@property (readonly, copy, atomic, nullable) INPerson *caller API_DEPRECATED("No longer supported.", ios(11.0, 14.5), macos(12.0, 12.0), watchos(4.0, 7.3));
@end
