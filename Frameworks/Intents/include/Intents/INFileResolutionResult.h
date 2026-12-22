#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INFile;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the file in a request.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INFileResolutionResult : INIntentResolutionResult
/// It is this file.
+ (nonnull instancetype)successWithResolvedFile:(nonnull INFile *)resolvedFile __attribute__((swift_name("success(with:)")));
/// It can be any of these files. The user is asked which.
+ (nonnull instancetype)disambiguationWithFilesToDisambiguate:(nonnull NSArray<INFile *> *)filesToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this file. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithFileToConfirm:(nullable INFile *)fileToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
