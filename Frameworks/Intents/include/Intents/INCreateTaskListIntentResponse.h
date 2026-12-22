#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INTaskList;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCreateTaskListIntentResponseCode : NSInteger;
typedef enum INCreateTaskListIntentResponseCode INCreateTaskListIntentResponseCode;

/// What can become of a request to create task list.
enum API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos) INCreateTaskListIntentResponseCode : NSInteger {
    /// Nothing was said.
    INCreateTaskListIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INCreateTaskListIntentResponseCodeReady,
    /// It is being done.
    INCreateTaskListIntentResponseCodeInProgress,
    /// It was done.
    INCreateTaskListIntentResponseCodeSuccess,
    /// It failed.
    INCreateTaskListIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INCreateTaskListIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to create task list.
API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INCreateTaskListIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INCreateTaskListIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INCreateTaskListIntentResponseCode code;
/// The created task list.
@property (readwrite, copy, atomic, nullable) INTaskList *createdTaskList;
@end

#ifdef __cplusplus
}
#endif
