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

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSetTaskAttributeIntent : INIntent
- (nonnull instancetype)initWithTargetTask:(nullable INTask *)targetTask taskTitle:(nullable INSpeakableString *)taskTitle status:(INTaskStatus)status priority:(INTaskPriority)priority spatialEventTrigger:(nullable INSpatialEventTrigger *)spatialEventTrigger temporalEventTrigger:(nullable INTemporalEventTrigger *)temporalEventTrigger __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(13.0), watchos(6.0), macos(10.15));
@property (readonly, copy, atomic, nullable) INTask *targetTask;
@property (readonly, copy, atomic, nullable) INSpeakableString *taskTitle API_AVAILABLE(ios(13.0), watchos(6.0));
@property (readonly, assign, atomic) INTaskStatus status;
@property (readonly, assign, atomic) INTaskPriority priority API_AVAILABLE(ios(13.0), watchos(6.0));
@property (readonly, copy, atomic, nullable) INSpatialEventTrigger *spatialEventTrigger;
@property (readonly, copy, atomic, nullable) INTemporalEventTrigger *temporalEventTrigger;
@end

@class INSetTaskAttributeIntentResponse;

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@protocol INSetTaskAttributeIntentHandling <NSObject>
- (void)handleSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent completion:(nonnull void (^)(INSetTaskAttributeIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent completion:(nonnull void (^)(INSetTaskAttributeIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveTargetTaskForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent withCompletion:(nonnull void (^)(INTaskResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTargetTask(for:with:)")));
- (void)resolveTaskTitleForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTaskTitle(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
- (void)resolveStatusForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent withCompletion:(nonnull void (^)(INTaskStatusResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveStatus(for:with:)")));
- (void)resolvePriorityForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent withCompletion:(nonnull void (^)(INTaskPriorityResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePriority(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
- (void)resolveSpatialEventTriggerForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent withCompletion:(nonnull void (^)(INSpatialEventTriggerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveSpatialEventTrigger(for:with:)")));
- (void)resolveTemporalEventTriggerForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent withCompletion:(nonnull void (^)(INTemporalEventTriggerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTemporalEventTrigger(for:with:)")));
- (void)resolveTemporalEventTriggerForSetTaskAttribute:(nonnull INSetTaskAttributeIntent *)intent completion:(nonnull void (^)(INSetTaskAttributeTemporalEventTriggerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTemporalEventTrigger(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif
