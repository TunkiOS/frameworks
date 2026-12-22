#pragma once
#include <os/availability.h>
#import <Intents/INTemporalEventTriggerResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAddTasksTemporalEventTriggerUnsupportedReason : NSInteger;
typedef enum INAddTasksTemporalEventTriggerUnsupportedReason INAddTasksTemporalEventTriggerUnsupportedReason;

enum API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos) INAddTasksTemporalEventTriggerUnsupportedReason : NSInteger {
    INAddTasksTemporalEventTriggerUnsupportedReasonTimeInPast = 1,
    INAddTasksTemporalEventTriggerUnsupportedReasonInvalidRecurrence
};

API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INAddTasksTemporalEventTriggerResolutionResult : INTemporalEventTriggerResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INAddTasksTemporalEventTriggerUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithTemporalEventTriggerResolutionResult:(nonnull INTemporalEventTriggerResolutionResult *)temporalEventTriggerResolutionResult;
@end

#ifdef __cplusplus
}
#endif
