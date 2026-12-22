#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INVisualCodeType.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INVisualCodeTypeResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedVisualCodeType:(INVisualCodeType)resolvedVisualCodeType __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)confirmationRequiredWithVisualCodeTypeToConfirm:(INVisualCodeType)visualCodeTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
