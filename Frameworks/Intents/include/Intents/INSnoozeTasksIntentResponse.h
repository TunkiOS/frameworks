#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INTask;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSnoozeTasksIntentResponseCode : NSInteger;
typedef enum INSnoozeTasksIntentResponseCode INSnoozeTasksIntentResponseCode;

enum API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos) INSnoozeTasksIntentResponseCode : NSInteger {
    INSnoozeTasksIntentResponseCodeUnspecified = 0,
    INSnoozeTasksIntentResponseCodeReady,
    INSnoozeTasksIntentResponseCodeInProgress,
    INSnoozeTasksIntentResponseCodeSuccess,
    INSnoozeTasksIntentResponseCodeFailure,
    INSnoozeTasksIntentResponseCodeFailureRequiringAppLaunch
};

API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSnoozeTasksIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INSnoozeTasksIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INSnoozeTasksIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) NSArray<INTask *> *snoozedTasks;
@end

#ifdef __cplusplus
}
#endif
