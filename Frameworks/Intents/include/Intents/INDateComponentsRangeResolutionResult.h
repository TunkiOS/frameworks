#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the date components range in a request.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INDateComponentsRangeResolutionResult : INIntentResolutionResult
/// It is this date components range.
+ (nonnull instancetype)successWithResolvedDateComponentsRange:(nonnull INDateComponentsRange *)resolvedDateComponentsRange __attribute__((swift_name("success(with:)")));
/// It can be any of these date components ranges. The user is asked which.
+ (nonnull instancetype)disambiguationWithDateComponentsRangesToDisambiguate:(nonnull NSArray<INDateComponentsRange *> *)dateComponentsRangesToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this date components range. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithDateComponentsRangeToConfirm:(nullable INDateComponentsRange *)dateComponentsRangeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
