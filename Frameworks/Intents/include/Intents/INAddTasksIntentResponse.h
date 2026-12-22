#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INTask;
@class INTaskList;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAddTasksIntentResponseCode : NSInteger;
typedef enum INAddTasksIntentResponseCode INAddTasksIntentResponseCode;

/// What can become of a request to add tasks.
enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INAddTasksIntentResponseCode : NSInteger {
    /// Nothing was said.
    INAddTasksIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INAddTasksIntentResponseCodeReady,
    /// It is being done.
    INAddTasksIntentResponseCodeInProgress,
    /// It was done.
    INAddTasksIntentResponseCodeSuccess,
    /// It failed.
    INAddTasksIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INAddTasksIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to add tasks.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INAddTasksIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INAddTasksIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INAddTasksIntentResponseCode code;
/// The modified task list.
@property (readwrite, copy, atomic, nullable) INTaskList *modifiedTaskList;
/// The added tasks.
@property (readwrite, copy, atomic, nullable) NSArray<INTask *> *addedTasks;
@end

#ifdef __cplusplus
}
#endif
