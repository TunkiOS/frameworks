#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INBalanceType.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INBalanceTypeResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedBalanceType:(INBalanceType)resolvedBalanceType __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)confirmationRequiredWithBalanceTypeToConfirm:(INBalanceType)balanceTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
