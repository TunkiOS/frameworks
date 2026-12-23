#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INDateSearchType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the date search type in a request.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INDateSearchTypeResolutionResult : INIntentResolutionResult
/// It is this date search type.
+ (nonnull instancetype)successWithResolvedDateSearchType:(INDateSearchType)resolvedDateSearchType __attribute__((swift_name("success(with:)")));
/// It may be this date search type. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithDateSearchTypeToConfirm:(INDateSearchType)dateSearchTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
