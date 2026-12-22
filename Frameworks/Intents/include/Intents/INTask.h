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

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INTask : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithTitle:(nonnull INSpeakableString *)title status:(INTaskStatus)status taskType:(INTaskType)taskType spatialEventTrigger:(nullable INSpatialEventTrigger *)spatialEventTrigger temporalEventTrigger:(nullable INTemporalEventTrigger *)temporalEventTrigger createdDateComponents:(nullable NSDateComponents *)createdDateComponents modifiedDateComponents:(nullable NSDateComponents *)modifiedDateComponents identifier:(nullable NSString *)identifier priority:(INTaskPriority)priority __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(13.0), watchos(6.0));
- (nonnull instancetype)initWithTitle:(nonnull INSpeakableString *)title status:(INTaskStatus)status taskType:(INTaskType)taskType spatialEventTrigger:(nullable INSpatialEventTrigger *)spatialEventTrigger temporalEventTrigger:(nullable INTemporalEventTrigger *)temporalEventTrigger createdDateComponents:(nullable NSDateComponents *)createdDateComponents modifiedDateComponents:(nullable NSDateComponents *)modifiedDateComponents identifier:(nullable NSString *)identifier;
@property (readonly, copy, atomic) INSpeakableString * _Nonnull title;
@property (readonly, assign, atomic) INTaskStatus status;
@property (readonly, copy, atomic, nullable) INSpatialEventTrigger *spatialEventTrigger;
@property (readonly, copy, atomic, nullable) INTemporalEventTrigger *temporalEventTrigger;
@property (readonly, copy, atomic, nullable) NSDateComponents *createdDateComponents;
@property (readonly, copy, atomic, nullable) NSDateComponents *modifiedDateComponents;
@property (readonly, copy, atomic, nullable) NSString *identifier;
@property (readonly, assign, atomic) INTaskType taskType;
@property (readonly, assign, atomic) INTaskPriority priority API_AVAILABLE(ios(13.0), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif
