#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCallRecordTypeOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the call record type options in a request.
API_AVAILABLE(ios(11.0), macos(12.0), watchos(4.0)) API_UNAVAILABLE(tvos)
@interface INCallRecordTypeOptionsResolutionResult : INIntentResolutionResult
/// It is this call record type options.
+ (nonnull instancetype)successWithResolvedCallRecordTypeOptions:(INCallRecordTypeOptions)resolvedCallRecordTypeOptions __attribute__((swift_name("success(with:)")));
/// It may be this call record type options. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithCallRecordTypeOptionsToConfirm:(INCallRecordTypeOptions)callRecordTypeOptionsToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
