#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INRelativeSetting.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRelativeSettingResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedRelativeSetting:(INRelativeSetting)resolvedRelativeSetting __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)successWithResolvedValue:(INRelativeSetting)resolvedValue API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(watchos, macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
+ (nonnull instancetype)confirmationRequiredWithRelativeSettingToConfirm:(INRelativeSetting)relativeSettingToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(INRelativeSetting)valueToConfirm API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(watchos, macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif
