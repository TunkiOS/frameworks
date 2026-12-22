#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INTaskPriority.h>
#import <Intents/INTaskStatus.h>
#import <Intents/INTaskType.h>

@class INSpatialEventTrigger;
@class INSpeakableString;
@class INTemporalEventTrigger;

#ifdef __cplusplus
extern "C" {
#endif

/// A task.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INTask : NSObject <NSCopying, NSSecureCoding>
/// Makes one from the given parts.
- (nonnull instancetype)initWithTitle:(nonnull INSpeakableString *)title status:(INTaskStatus)status taskType:(INTaskType)taskType spatialEventTrigger:(nullable INSpatialEventTrigger *)spatialEventTrigger temporalEventTrigger:(nullable INTemporalEventTrigger *)temporalEventTrigger createdDateComponents:(nullable NSDateComponents *)createdDateComponents modifiedDateComponents:(nullable NSDateComponents *)modifiedDateComponents identifier:(nullable NSString *)identifier priority:(INTaskPriority)priority __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(13.0), watchos(6.0));
/// Makes one from the given parts.
- (nonnull instancetype)initWithTitle:(nonnull INSpeakableString *)title status:(INTaskStatus)status taskType:(INTaskType)taskType spatialEventTrigger:(nullable INSpatialEventTrigger *)spatialEventTrigger temporalEventTrigger:(nullable INTemporalEventTrigger *)temporalEventTrigger createdDateComponents:(nullable NSDateComponents *)createdDateComponents modifiedDateComponents:(nullable NSDateComponents *)modifiedDateComponents identifier:(nullable NSString *)identifier;
/// Its title.
@property (readonly, copy, atomic) INSpeakableString * _Nonnull title;
/// How it is.
@property (readonly, assign, atomic) INTaskStatus status;
/// The spatial event trigger.
@property (readonly, copy, atomic, nullable) INSpatialEventTrigger *spatialEventTrigger;
/// The temporal event trigger.
@property (readonly, copy, atomic, nullable) INTemporalEventTrigger *temporalEventTrigger;
/// The created date components.
@property (readonly, copy, atomic, nullable) NSDateComponents *createdDateComponents;
/// The modified date components.
@property (readonly, copy, atomic, nullable) NSDateComponents *modifiedDateComponents;
/// What tells it from others.
@property (readonly, copy, atomic, nullable) NSString *identifier;
/// The task type.
@property (readonly, assign, atomic) INTaskType taskType;
/// The priority.
@property (readonly, assign, atomic) INTaskPriority priority API_AVAILABLE(ios(13.0), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif
