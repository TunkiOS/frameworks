#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INBalanceType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the balance type in a request.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INBalanceTypeResolutionResult : INIntentResolutionResult
/// It is this balance type.
+ (nonnull instancetype)successWithResolvedBalanceType:(INBalanceType)resolvedBalanceType __attribute__((swift_name("success(with:)")));
/// It may be this balance type. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithBalanceTypeToConfirm:(INBalanceType)balanceTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
