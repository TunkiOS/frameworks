#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INCreateTaskListIntent : INIntent
- (nonnull instancetype)initWithTitle:(nullable INSpeakableString *)title taskTitles:(nullable NSArray<INSpeakableString *> *)taskTitles groupName:(nullable INSpeakableString *)groupName __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INSpeakableString *title;
@property (readonly, copy, atomic, nullable) NSArray<INSpeakableString *> *taskTitles;
@property (readonly, copy, atomic, nullable) INSpeakableString *groupName;
@end

@class INCreateTaskListIntentResponse;

API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INCreateTaskListIntentHandling <NSObject>
- (void)handleCreateTaskList:(nonnull INCreateTaskListIntent *)intent completion:(nonnull void (^)(INCreateTaskListIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmCreateTaskList:(nonnull INCreateTaskListIntent *)intent completion:(nonnull void (^)(INCreateTaskListIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveTitleForCreateTaskList:(nonnull INCreateTaskListIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTitle(for:with:)")));
- (void)resolveTaskTitlesForCreateTaskList:(nonnull INCreateTaskListIntent *)intent withCompletion:(nonnull void (^)(NSArray<INSpeakableStringResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveTaskTitles(for:with:)")));
- (void)resolveGroupNameForCreateTaskList:(nonnull INCreateTaskListIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveGroupName(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
