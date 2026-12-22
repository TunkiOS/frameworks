#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INDeleteTasksTaskListResolutionResult;
@class INDeleteTasksTaskResolutionResult;
@class INTask;
@class INTaskList;
@class INTaskListResolutionResult;
@class INTaskResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INDeleteTasksIntent : INIntent
- (nonnull instancetype)initWithTaskList:(nullable INTaskList *)taskList tasks:(nullable NSArray<INTask *> *)tasks all:(nullable NSNumber *)all __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) INTaskList *taskList;
@property (readonly, copy, atomic, nullable) NSArray<INTask *> *tasks;
@property (readonly, copy, atomic, nullable) NSNumber *all __attribute__((swift_private));
@end

@class INDeleteTasksIntentResponse;

API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INDeleteTasksIntentHandling <NSObject>
- (void)handleDeleteTasks:(nonnull INDeleteTasksIntent *)intent completion:(nonnull void (^)(INDeleteTasksIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmDeleteTasks:(nonnull INDeleteTasksIntent *)intent completion:(nonnull void (^)(INDeleteTasksIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveTaskListForDeleteTasks:(nonnull INDeleteTasksIntent *)intent withCompletion:(nonnull void (^)(INDeleteTasksTaskListResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTaskList(for:with:)")));
- (void)resolveTasksForDeleteTasks:(nonnull INDeleteTasksIntent *)intent withCompletion:(nonnull void (^)(NSArray<INDeleteTasksTaskResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveTasks(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
