#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INDateComponentsRangeResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedDateComponentsRange:(nonnull INDateComponentsRange *)resolvedDateComponentsRange __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithDateComponentsRangesToDisambiguate:(nonnull NSArray<INDateComponentsRange *> *)dateComponentsRangesToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithDateComponentsRangeToConfirm:(nullable INDateComponentsRange *)dateComponentsRangeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
