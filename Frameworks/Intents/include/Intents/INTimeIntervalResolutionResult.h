#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the time interval in a request.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INTimeIntervalResolutionResult : INIntentResolutionResult
/// It is this time interval.
+ (nonnull instancetype)successWithResolvedTimeInterval:(NSTimeInterval)resolvedTimeInterval __attribute__((swift_name("success(with:)")));
/// It may be this time interval. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithTimeIntervalToConfirm:(NSTimeInterval)timeIntervalToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
