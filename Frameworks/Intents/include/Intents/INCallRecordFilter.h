#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INCallCapability.h>
#import <Intents/INCallRecordTypeOptions.h>

@class INPerson;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(12.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INCallRecordFilter : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithParticipants:(nullable NSArray<INPerson *> *)participants callTypes:(INCallRecordTypeOptions)callTypes callCapability:(INCallCapability)callCapability __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *participants;
@property (readonly, assign, atomic) INCallRecordTypeOptions callTypes;
@property (readonly, assign, atomic) INCallCapability callCapability;
@end

#ifdef __cplusplus
}
#endif
