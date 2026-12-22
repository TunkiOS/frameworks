#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to create task list.
API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INCreateTaskListIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithTitle:(nullable INSpeakableString *)title taskTitles:(nullable NSArray<INSpeakableString *> *)taskTitles groupName:(nullable INSpeakableString *)groupName __attribute__((objc_designated_initializer));
/// Its title.
@property (readonly, copy, atomic, nullable) INSpeakableString *title;
/// The task titles.
@property (readonly, copy, atomic, nullable) NSArray<INSpeakableString *> *taskTitles;
/// The group name.
@property (readonly, copy, atomic, nullable) INSpeakableString *groupName;
@end

@class INCreateTaskListIntentResponse;

/// Something that can create task list.
API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INCreateTaskListIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleCreateTaskList:(nonnull INCreateTaskListIntent *)intent completion:(nonnull void (^)(INCreateTaskListIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmCreateTaskList:(nonnull INCreateTaskListIntent *)intent completion:(nonnull void (^)(INCreateTaskListIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the title, and calls the block with what the app makes of it.
- (void)resolveTitleForCreateTaskList:(nonnull INCreateTaskListIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTitle(for:with:)")));
/// Looks at the task titles, and calls the block with what the app makes of it.
- (void)resolveTaskTitlesForCreateTaskList:(nonnull INCreateTaskListIntent *)intent withCompletion:(nonnull void (^)(NSArray<INSpeakableStringResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveTaskTitles(for:with:)")));
/// Looks at the group name, and calls the block with what the app makes of it.
- (void)resolveGroupNameForCreateTaskList:(nonnull INCreateTaskListIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveGroupName(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
