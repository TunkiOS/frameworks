#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INBillType.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INBillTypeResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedBillType:(INBillType)resolvedBillType __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)successWithResolvedValue:(INBillType)resolvedValue API_DEPRECATED("No longer supported.", ios(10.3, 11.0), watchos(3.2, 4.0)) API_UNAVAILABLE(macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
+ (nonnull instancetype)confirmationRequiredWithBillTypeToConfirm:(INBillType)billTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(INBillType)valueToConfirm API_DEPRECATED("No longer supported.", ios(10.3, 11.0), watchos(3.2, 4.0)) API_UNAVAILABLE(macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif
