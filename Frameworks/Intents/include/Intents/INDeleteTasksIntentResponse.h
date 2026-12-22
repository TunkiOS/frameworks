#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INTask;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INDeleteTasksIntentResponseCode : NSInteger;
typedef enum INDeleteTasksIntentResponseCode INDeleteTasksIntentResponseCode;

enum API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 8.0)) API_UNAVAILABLE(macos, tvos) INDeleteTasksIntentResponseCode : NSInteger {
    INDeleteTasksIntentResponseCodeUnspecified = 0,
    INDeleteTasksIntentResponseCodeReady,
    INDeleteTasksIntentResponseCodeInProgress,
    INDeleteTasksIntentResponseCodeSuccess,
    INDeleteTasksIntentResponseCodeFailure,
    INDeleteTasksIntentResponseCodeFailureRequiringAppLaunch
};

API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INDeleteTasksIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INDeleteTasksIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INDeleteTasksIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) NSArray<INTask *> *deletedTasks;
@end

#ifdef __cplusplus
}
#endif
