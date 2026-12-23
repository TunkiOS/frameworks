#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INNoteContent;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the note content in a request.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INNoteContentResolutionResult : INIntentResolutionResult
/// It is this note content.
+ (nonnull instancetype)successWithResolvedNoteContent:(nonnull INNoteContent *)resolvedNoteContent __attribute__((swift_name("success(with:)")));
/// It can be any of these note contents. The user is asked which.
+ (nonnull instancetype)disambiguationWithNoteContentsToDisambiguate:(nonnull NSArray<INNoteContent *> *)noteContentsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this note content. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithNoteContentToConfirm:(nullable INNoteContent *)noteContentToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
