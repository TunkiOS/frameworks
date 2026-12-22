#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INNote;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCreateNoteIntentResponseCode : NSInteger;
typedef enum INCreateNoteIntentResponseCode INCreateNoteIntentResponseCode;

enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INCreateNoteIntentResponseCode : NSInteger {
    INCreateNoteIntentResponseCodeUnspecified = 0,
    INCreateNoteIntentResponseCodeReady,
    INCreateNoteIntentResponseCodeInProgress,
    INCreateNoteIntentResponseCodeSuccess,
    INCreateNoteIntentResponseCodeFailure,
    INCreateNoteIntentResponseCodeFailureRequiringAppLaunch
};

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INCreateNoteIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INCreateNoteIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INCreateNoteIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) INNote *createdNote;
@end

#ifdef __cplusplus
}
#endif
