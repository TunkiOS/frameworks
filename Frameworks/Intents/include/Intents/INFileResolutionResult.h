#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INFile;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INFileResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedFile:(nonnull INFile *)resolvedFile __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithFilesToDisambiguate:(nonnull NSArray<INFile *> *)filesToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithFileToConfirm:(nullable INFile *)fileToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
