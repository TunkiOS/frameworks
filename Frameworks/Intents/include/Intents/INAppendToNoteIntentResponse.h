#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INNote;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAppendToNoteIntentResponseCode : NSInteger;
typedef enum INAppendToNoteIntentResponseCode INAppendToNoteIntentResponseCode;

/// What can become of a request to append to note.
enum API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos) INAppendToNoteIntentResponseCode : NSInteger {
    /// Nothing was said.
    INAppendToNoteIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INAppendToNoteIntentResponseCodeReady,
    /// It is being done.
    INAppendToNoteIntentResponseCodeInProgress,
    /// It was done.
    INAppendToNoteIntentResponseCodeSuccess,
    /// It failed.
    INAppendToNoteIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INAppendToNoteIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: cannot update password protected note.
    INAppendToNoteIntentResponseCodeFailureCannotUpdatePasswordProtectedNote
};

/// The answer to a request to append to note.
API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INAppendToNoteIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INAppendToNoteIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INAppendToNoteIntentResponseCode code;
/// The note.
@property (readwrite, copy, atomic, nullable) INNote *note;
@end

#ifdef __cplusplus
}
#endif
