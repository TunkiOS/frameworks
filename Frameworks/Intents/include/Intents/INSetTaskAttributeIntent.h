#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INTaskPriority.h>
#import <Intents/INTaskStatus.h>

@class INSetTaskAttributeTemporalEventTriggerResolutionResult;
@class INSpatialEventTrigger;
@class INSpatialEventTriggerResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;
@class INTask;
@class INTaskPriorityResolutionResult;
@class INTaskResolutionResult;
@class INTaskStatusResolutionResult;
@class INTemporalEventTrigger;
@class INTemporalEventTriggerResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to set task attribute.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSetTaskAttributeIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithTargetTask:(nullable INTask *)targetTask taskTitle:(nullable INSpeakableString *)taskTitle status:(INTaskStatus)status priority:(INTaskPriority)priority spatialEventTrigger:(nullable INSpatialEventTrigger *)spatialEventTrigger temporalEventTrigger:(nullable INTemporalEventTrigger *)temporalEventTrigger __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(13.0), watchos(6.0), macos(10.15));
/// The target task.
@property (readonly, copy, atomic, nullable) INTask *targetTask;
/// The task title.
@property (readonly, copy, atomic, nullable) INSpeakableString *taskTitle API_AVAILABLE(ios(13.0), watchos(6.0));
/// How it is.
@property (readonly, assign, atomic) INTaskStatus status;
/// The priority.
@property (readonly, assign, atomic) INTaskPriority priority API_AVAILABLE(ios(13.0), watchos(6.0));
/// The spatial event trigger.
@property (readonly, copy, atomic, nullable) INSpatialEventTrigger *spatialEventTrigger;
/// The temporal event trigger.
@property (readonly, copy, atomic, nullable) INTemporalEventTrigger *temporalEventTrigger;
@end

@class INSetTaskAttributeIntentResponse;

/// Something that can set task attribute.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@protocol INSetTaskAttributeIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent completion:(nonnull void (^)(INSetTaskAttributeIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent completion:(nonnull void (^)(INSetTaskAttributeIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the target task, and calls the block with what the app makes of it.
- (void)resolveTargetTaskForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent withCompletion:(nonnull void (^)(INTaskResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTargetTask(for:with:)")));
/// Looks at the task title, and calls the block with what the app makes of it.
- (void)resolveTaskTitleForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTaskTitle(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
/// Looks at the status, and calls the block with what the app makes of it.
- (void)resolveStatusForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent withCompletion:(nonnull void (^)(INTaskStatusResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveStatus(for:with:)")));
/// Looks at the priority, and calls the block with what the app makes of it.
- (void)resolvePriorityForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent withCompletion:(nonnull void (^)(INTaskPriorityResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePriority(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
/// Looks at the spatial event trigger, and calls the block with what the app makes of it.
- (void)resolveSpatialEventTriggerForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent withCompletion:(nonnull void (^)(INSpatialEventTriggerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveSpatialEventTrigger(for:with:)")));
/// Looks at the temporal event trigger, and calls the block with what the app makes of it.
- (void)resolveTemporalEventTriggerForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent withCompletion:(nonnull void (^)(INTemporalEventTriggerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTemporalEventTrigger(for:with:)")));
/// Looks at the temporal event trigger, and calls the block with what the app makes of it.
- (void)resolveTemporalEventTriggerForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent completion:(nonnull void (^)(INSetTaskAttributeTemporalEventTriggerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTemporalEventTrigger(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif
