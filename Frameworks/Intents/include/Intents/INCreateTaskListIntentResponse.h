#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INTaskList;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCreateTaskListIntentResponseCode : NSInteger;
typedef enum INCreateTaskListIntentResponseCode INCreateTaskListIntentResponseCode;

enum API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos) INCreateTaskListIntentResponseCode : NSInteger {
    INCreateTaskListIntentResponseCodeUnspecified = 0,
    INCreateTaskListIntentResponseCodeReady,
    INCreateTaskListIntentResponseCodeInProgress,
    INCreateTaskListIntentResponseCodeSuccess,
    INCreateTaskListIntentResponseCodeFailure,
    INCreateTaskListIntentResponseCodeFailureRequiringAppLaunch
};

API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INCreateTaskListIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INCreateTaskListIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INCreateTaskListIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) INTaskList *createdTaskList;
@end

#ifdef __cplusplus
}
#endif
