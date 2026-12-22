#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INNote;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the note in a request.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INNoteResolutionResult : INIntentResolutionResult
/// It is this note.
+ (nonnull instancetype)successWithResolvedNote:(nonnull INNote *)resolvedNote __attribute__((swift_name("success(with:)")));
/// It can be any of these notes. The user is asked which.
+ (nonnull instancetype)disambiguationWithNotesToDisambiguate:(nonnull NSArray<INNote *> *)notesToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this note. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithNoteToConfirm:(nullable INNote *)noteToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
