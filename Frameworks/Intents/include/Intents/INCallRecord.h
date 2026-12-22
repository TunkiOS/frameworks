#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INCallCapability.h>
#import <Intents/INCallRecordType.h>

@class INPerson;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macos(12.0), watchos(4.0)) API_UNAVAILABLE(tvos)
@interface INCallRecord : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier dateCreated:(nullable NSDate *)dateCreated callRecordType:(INCallRecordType)callRecordType callCapability:(INCallCapability)callCapability callDuration:(nullable NSNumber *)callDuration unseen:(nullable NSNumber *)unseen participants:(nullable NSArray<INPerson *> *)participants numberOfCalls:(nullable NSNumber *)numberOfCalls isCallerIdBlocked:(nullable NSNumber *)isCallerIdBlocked __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(14.5), watchos(7.3));
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier dateCreated:(nullable NSDate *)dateCreated callRecordType:(INCallRecordType)callRecordType callCapability:(INCallCapability)callCapability callDuration:(nullable NSNumber *)callDuration unseen:(nullable NSNumber *)unseen __attribute__((swift_private));
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier dateCreated:(nullable NSDate *)dateCreated callRecordType:(INCallRecordType)callRecordType callCapability:(INCallCapability)callCapability callDuration:(nullable NSNumber *)callDuration unseen:(nullable NSNumber *)unseen numberOfCalls:(nullable NSNumber *)numberOfCalls __attribute__((swift_private)) API_AVAILABLE(ios(13.0), watchos(6.0));
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
@property (readonly, copy, atomic, nullable) NSDate *dateCreated;
@property (readonly, assign, atomic) INCallRecordType callRecordType;
@property (readonly, copy, atomic, nullable) NSNumber *callDuration __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSNumber *unseen __attribute__((swift_private));
@property (readonly, assign, atomic) INCallCapability callCapability;
@property (readonly, copy, atomic, nullable) NSNumber *numberOfCalls __attribute__((swift_private)) API_AVAILABLE(ios(13.0), watchos(6.0));
@property (readonly, copy, atomic, nullable) NSNumber *isCallerIdBlocked __attribute__((swift_private)) API_AVAILABLE(ios(14.5), watchos(7.3));
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *participants API_AVAILABLE(ios(14.5), watchos(7.3));
@end

#ifdef __cplusplus
}
#endif
