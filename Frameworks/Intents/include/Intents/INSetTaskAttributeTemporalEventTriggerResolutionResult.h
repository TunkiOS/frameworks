#pragma once
#include <os/availability.h>
#import <Intents/INTemporalEventTriggerResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSetTaskAttributeTemporalEventTriggerUnsupportedReason : NSInteger;
typedef enum INSetTaskAttributeTemporalEventTriggerUnsupportedReason INSetTaskAttributeTemporalEventTriggerUnsupportedReason;

enum API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos) INSetTaskAttributeTemporalEventTriggerUnsupportedReason : NSInteger {
    INSetTaskAttributeTemporalEventTriggerUnsupportedReasonTimeInPast = 1,
    INSetTaskAttributeTemporalEventTriggerUnsupportedReasonInvalidRecurrence
};

API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSetTaskAttributeTemporalEventTriggerResolutionResult : INTemporalEventTriggerResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INSetTaskAttributeTemporalEventTriggerUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithTemporalEventTriggerResolutionResult:(nonnull INTemporalEventTriggerResolutionResult *)temporalEventTriggerResolutionResult;
@end

#ifdef __cplusplus
}
#endif
