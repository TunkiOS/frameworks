#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INMediaAffinityType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the media affinity type in a request.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INMediaAffinityTypeResolutionResult : INIntentResolutionResult
/// It is this media affinity type.
+ (nonnull instancetype)successWithResolvedMediaAffinityType:(INMediaAffinityType)resolvedMediaAffinityType __attribute__((swift_name("success(with:)")));
/// It may be this media affinity type. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithMediaAffinityTypeToConfirm:(INMediaAffinityType)mediaAffinityTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
