#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INNote;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCreateNoteIntentResponseCode : NSInteger;
typedef enum INCreateNoteIntentResponseCode INCreateNoteIntentResponseCode;

/// What can become of a request to create note.
enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INCreateNoteIntentResponseCode : NSInteger {
    /// Nothing was said.
    INCreateNoteIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INCreateNoteIntentResponseCodeReady,
    /// It is being done.
    INCreateNoteIntentResponseCodeInProgress,
    /// It was done.
    INCreateNoteIntentResponseCodeSuccess,
    /// It failed.
    INCreateNoteIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INCreateNoteIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to create note.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INCreateNoteIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INCreateNoteIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INCreateNoteIntentResponseCode code;
/// The created note.
@property (readwrite, copy, atomic, nullable) INNote *createdNote;
@end

#ifdef __cplusplus
}
#endif
