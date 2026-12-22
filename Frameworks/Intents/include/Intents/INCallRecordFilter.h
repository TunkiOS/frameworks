#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INCallCapability.h>
#import <Intents/INCallRecordTypeOptions.h>

@class INPerson;

#ifdef __cplusplus
extern "C" {
#endif

/// Which calls are meant.
API_AVAILABLE(ios(14.0), macos(12.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INCallRecordFilter : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithParticipants:(nullable NSArray<INPerson *> *)participants callTypes:(INCallRecordTypeOptions)callTypes callCapability:(INCallCapability)callCapability __attribute__((objc_designated_initializer));
/// The participants.
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *participants;
/// The call types.
@property (readonly, assign, atomic) INCallRecordTypeOptions callTypes;
/// The call capability.
@property (readonly, assign, atomic) INCallCapability callCapability;
@end

#ifdef __cplusplus
}
#endif
