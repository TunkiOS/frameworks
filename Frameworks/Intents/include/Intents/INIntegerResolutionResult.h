#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0))
@interface INIntegerResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedValue:(NSInteger)resolvedValue __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(nullable NSNumber *)valueToConfirm __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
