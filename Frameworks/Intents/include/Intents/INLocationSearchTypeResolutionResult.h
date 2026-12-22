#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INLocationSearchType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the location search type in a request.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INLocationSearchTypeResolutionResult : INIntentResolutionResult
/// It is this location search type.
+ (nonnull instancetype)successWithResolvedLocationSearchType:(INLocationSearchType)resolvedLocationSearchType __attribute__((swift_name("success(with:)")));
/// It may be this location search type. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithLocationSearchTypeToConfirm:(INLocationSearchType)locationSearchTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
