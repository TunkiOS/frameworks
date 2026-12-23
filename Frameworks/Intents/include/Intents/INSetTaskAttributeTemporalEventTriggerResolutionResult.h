#pragma once
#include <os/availability.h>
#import <Intents/INTemporalEventTriggerResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSetTaskAttributeTemporalEventTriggerUnsupportedReason : NSInteger;
typedef enum INSetTaskAttributeTemporalEventTriggerUnsupportedReason INSetTaskAttributeTemporalEventTriggerUnsupportedReason;

/// Why the temporal event trigger in a request can't be used.
enum API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos) INSetTaskAttributeTemporalEventTriggerUnsupportedReason : NSInteger {
    /// Time in past.
    INSetTaskAttributeTemporalEventTriggerUnsupportedReasonTimeInPast = 1,
    /// Invalid recurrence.
    INSetTaskAttributeTemporalEventTriggerUnsupportedReasonInvalidRecurrence
};

/// What an app makes of the temporal event trigger in a request of one kind.
API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSetTaskAttributeTemporalEventTriggerResolutionResult : INTemporalEventTriggerResolutionResult
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INSetTaskAttributeTemporalEventTriggerUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithTemporalEventTriggerResolutionResult:(nonnull INTemporalEventTriggerResolutionResult *)temporalEventTriggerResolutionResult;
@end

#ifdef __cplusplus
}
#endif
