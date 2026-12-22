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

API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSnoozeTasksIntent : INIntent
- (nonnull instancetype)initWithTasks:(nullable NSArray<INTask *> *)tasks nextTriggerTime:(nullable INDateComponentsRange *)nextTriggerTime all:(nullable NSNumber *)all __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSArray<INTask *> *tasks;
@property (readonly, copy, atomic, nullable) INDateComponentsRange *nextTriggerTime;
@property (readonly, copy, atomic, nullable) NSNumber *all __attribute__((swift_private));
@end

@class INSnoozeTasksIntentResponse;

API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@protocol INSnoozeTasksIntentHandling <NSObject>
- (void)handleSnoozeTasks:(nonnull INSnoozeTasksIntent *)intent completion:(nonnull void (^)(INSnoozeTasksIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSnoozeTasks:(nonnull INSnoozeTasksIntent *)intent completion:(nonnull void (^)(INSnoozeTasksIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveTasksForSnoozeTasks:(nonnull INSnoozeTasksIntent *)intent withCompletion:(nonnull void (^)(NSArray<INSnoozeTasksTaskResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveTasks(for:with:)")));
- (void)resolveNextTriggerTimeForSnoozeTasks:(nonnull INSnoozeTasksIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveNextTriggerTime(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
