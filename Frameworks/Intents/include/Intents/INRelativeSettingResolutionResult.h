#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INRelativeSetting.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the relative setting in a request.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRelativeSettingResolutionResult : INIntentResolutionResult
/// It is this relative setting.
+ (nonnull instancetype)successWithResolvedRelativeSetting:(INRelativeSetting)resolvedRelativeSetting __attribute__((swift_name("success(with:)")));
/// It is this value.
+ (nonnull instancetype)successWithResolvedValue:(INRelativeSetting)resolvedValue API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(watchos, macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// It may be this relative setting. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithRelativeSettingToConfirm:(INRelativeSetting)relativeSettingToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
/// It may be this value. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(INRelativeSetting)valueToConfirm API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(watchos, macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif
