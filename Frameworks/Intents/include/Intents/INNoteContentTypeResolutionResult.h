#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INNoteContentType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the note content type in a request.
API_DEPRECATED("No longer supported.", ios(11.0, 13.0), watchos(4.0, 6.0)) API_UNAVAILABLE(macos, tvos)
@interface INNoteContentTypeResolutionResult : INIntentResolutionResult
/// It is this note content type.
+ (nonnull instancetype)successWithResolvedNoteContentType:(INNoteContentType)resolvedNoteContentType __attribute__((swift_name("success(with:)")));
/// It may be this note content type. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithNoteContentTypeToConfirm:(INNoteContentType)noteContentTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
