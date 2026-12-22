#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INNoteContent;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INNoteContentResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedNoteContent:(nonnull INNoteContent *)resolvedNoteContent __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithNoteContentsToDisambiguate:(nonnull NSArray<INNoteContent *> *)noteContentsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithNoteContentToConfirm:(nullable INNoteContent *)noteContentToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
