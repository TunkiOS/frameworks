#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INTask;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSnoozeTasksIntentResponseCode : NSInteger;
typedef enum INSnoozeTasksIntentResponseCode INSnoozeTasksIntentResponseCode;

/// What can become of a request to snooze tasks.
enum API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos) INSnoozeTasksIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSnoozeTasksIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSnoozeTasksIntentResponseCodeReady,
    /// It is being done.
    INSnoozeTasksIntentResponseCodeInProgress,
    /// It was done.
    INSnoozeTasksIntentResponseCodeSuccess,
    /// It failed.
    INSnoozeTasksIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSnoozeTasksIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to snooze tasks.
API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSnoozeTasksIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSnoozeTasksIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSnoozeTasksIntentResponseCode code;
/// The snoozed tasks.
@property (readwrite, copy, atomic, nullable) NSArray<INTask *> *snoozedTasks;
@end

#ifdef __cplusplus
}
#endif
