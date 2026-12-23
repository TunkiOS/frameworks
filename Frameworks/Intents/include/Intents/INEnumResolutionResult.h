#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the enum in a request.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INEnumResolutionResult : INIntentResolutionResult
/// It is this value.
+ (nonnull instancetype)successWithResolvedValue:(NSInteger)resolvedValue __attribute__((swift_private));
/// It may be this value. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(NSInteger)valueToConfirm __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
