#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INTask;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INDeleteTasksIntentResponseCode : NSInteger;
typedef enum INDeleteTasksIntentResponseCode INDeleteTasksIntentResponseCode;

/// What can become of a request to delete tasks.
enum API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 8.0)) API_UNAVAILABLE(macos, tvos) INDeleteTasksIntentResponseCode : NSInteger {
    /// Nothing was said.
    INDeleteTasksIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INDeleteTasksIntentResponseCodeReady,
    /// It is being done.
    INDeleteTasksIntentResponseCodeInProgress,
    /// It was done.
    INDeleteTasksIntentResponseCodeSuccess,
    /// It failed.
    INDeleteTasksIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INDeleteTasksIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to delete tasks.
API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INDeleteTasksIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INDeleteTasksIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INDeleteTasksIntentResponseCode code;
/// The deleted tasks.
@property (readwrite, copy, atomic, nullable) NSArray<INTask *> *deletedTasks;
@end

#ifdef __cplusplus
}
#endif
