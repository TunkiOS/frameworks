#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INNote;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INNoteResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedNote:(nonnull INNote *)resolvedNote __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithNotesToDisambiguate:(nonnull NSArray<INNote *> *)notesToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithNoteToConfirm:(nullable INNote *)noteToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
