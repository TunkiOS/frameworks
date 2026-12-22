#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INTaskPriority.h>

@class INAddTasksTargetTaskListResolutionResult;
@class INAddTasksTemporalEventTriggerResolutionResult;
@class INSpatialEventTrigger;
@class INSpatialEventTriggerResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;
@class INTaskList;
@class INTaskListResolutionResult;
@class INTaskPriorityResolutionResult;
@class INTemporalEventTrigger;
@class INTemporalEventTriggerResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INAddTasksIntent : INIntent
- (nonnull instancetype)initWithTargetTaskList:(nullable INTaskList *)targetTaskList taskTitles:(nullable NSArray<INSpeakableString *> *)taskTitles spatialEventTrigger:(nullable INSpatialEventTrigger *)spatialEventTrigger temporalEventTrigger:(nullable INTemporalEventTrigger *)temporalEventTrigger priority:(INTaskPriority)priority __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(13.0), watchos(6.0));
@property (readonly, copy, atomic, nullable) INTaskList *targetTaskList;
@property (readonly, copy, atomic, nullable) NSArray<INSpeakableString *> *taskTitles;
@property (readonly, copy, atomic, nullable) INSpatialEventTrigger *spatialEventTrigger;
@property (readonly, copy, atomic, nullable) INTemporalEventTrigger *temporalEventTrigger;
@property (readonly, assign, atomic) INTaskPriority priority API_AVAILABLE(ios(13.0), watchos(6.0));
@end

@class INAddTasksIntentResponse;

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@protocol INAddTasksIntentHandling <NSObject>
- (void)handleAddTasks:(nonnull INAddTasksIntent *)intent completion:(nonnull void (^)(INAddTasksIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmAddTasks:(nonnull INAddTasksIntent *)intent completion:(nonnull void (^)(INAddTasksIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveTargetTaskListForAddTasks:(nonnull INAddTasksIntent *)intent withCompletion:(nonnull void (^)(INTaskListResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTargetTaskList(for:with:)")));
- (void)resolveTargetTaskListForAddTasks:(nonnull INAddTasksIntent *)intent completion:(nonnull void (^)(INAddTasksTargetTaskListResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTargetTaskList(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
- (void)resolveTaskTitlesForAddTasks:(nonnull INAddTasksIntent *)intent withCompletion:(nonnull void (^)(NSArray<INSpeakableStringResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveTaskTitles(for:with:)")));
- (void)resolveSpatialEventTriggerForAddTasks:(nonnull INAddTasksIntent *)intent withCompletion:(nonnull void (^)(INSpatialEventTriggerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveSpatialEventTrigger(for:with:)")));
- (void)resolveTemporalEventTriggerForAddTasks:(nonnull INAddTasksIntent *)intent withCompletion:(nonnull void (^)(INTemporalEventTriggerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTemporalEventTrigger(for:with:)")));
- (void)resolveTemporalEventTriggerForAddTasks:(nonnull INAddTasksIntent *)intent completion:(nonnull void (^)(INAddTasksTemporalEventTriggerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTemporalEventTrigger(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
- (void)resolvePriorityForAddTasks:(nonnull INAddTasksIntent *)intent withCompletion:(nonnull void (^)(INTaskPriorityResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePriority(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif
