#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INDateComponentsRange;
@class INDateComponentsRangeResolutionResult;
@class INSnoozeTasksTaskResolutionResult;
@class INTask;
@class INTaskResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to snooze tasks.
API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSnoozeTasksIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithTasks:(nullable NSArray<INTask *> *)tasks nextTriggerTime:(nullable INDateComponentsRange *)nextTriggerTime all:(nullable NSNumber *)all __attribute__((objc_designated_initializer)) __attribute__((swift_private));
/// The tasks.
@property (readonly, copy, atomic, nullable) NSArray<INTask *> *tasks;
/// The next trigger time.
@property (readonly, copy, atomic, nullable) INDateComponentsRange *nextTriggerTime;
/// Whether all of them are meant.
@property (readonly, copy, atomic, nullable) NSNumber *all __attribute__((swift_private));
@end

@class INSnoozeTasksIntentResponse;

/// Something that can snooze tasks.
API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@protocol INSnoozeTasksIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSnoozeTasks:(nonnull INSnoozeTasksIntent *)intent completion:(nonnull void (^)(INSnoozeTasksIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSnoozeTasks:(nonnull INSnoozeTasksIntent *)intent completion:(nonnull void (^)(INSnoozeTasksIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the tasks, and calls the block with what the app makes of it.
- (void)resolveTasksForSnoozeTasks:(nonnull INSnoozeTasksIntent *)intent withCompletion:(nonnull void (^)(NSArray<INSnoozeTasksTaskResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveTasks(for:with:)")));
/// Looks at the next trigger time, and calls the block with what the app makes of it.
- (void)resolveNextTriggerTimeForSnoozeTasks:(nonnull INSnoozeTasksIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveNextTriggerTime(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
