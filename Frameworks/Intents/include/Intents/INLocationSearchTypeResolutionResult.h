#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INLocationSearchType.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INLocationSearchTypeResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedLocationSearchType:(INLocationSearchType)resolvedLocationSearchType __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)confirmationRequiredWithLocationSearchTypeToConfirm:(INLocationSearchType)locationSearchTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
