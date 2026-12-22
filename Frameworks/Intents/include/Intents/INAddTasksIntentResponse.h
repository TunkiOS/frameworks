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

enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INAddTasksIntentResponseCode : NSInteger {
    INAddTasksIntentResponseCodeUnspecified = 0,
    INAddTasksIntentResponseCodeReady,
    INAddTasksIntentResponseCodeInProgress,
    INAddTasksIntentResponseCodeSuccess,
    INAddTasksIntentResponseCodeFailure,
    INAddTasksIntentResponseCodeFailureRequiringAppLaunch
};

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INAddTasksIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INAddTasksIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INAddTasksIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) INTaskList *modifiedTaskList;
@property (readwrite, copy, atomic, nullable) NSArray<INTask *> *addedTasks;
@end

#ifdef __cplusplus
}
#endif
