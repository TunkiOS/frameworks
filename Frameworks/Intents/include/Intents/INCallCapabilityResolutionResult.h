#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCallCapability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(12.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INCallCapabilityResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedCallCapability:(INCallCapability)resolvedCallCapability __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)confirmationRequiredWithCallCapabilityToConfirm:(INCallCapability)callCapabilityToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
