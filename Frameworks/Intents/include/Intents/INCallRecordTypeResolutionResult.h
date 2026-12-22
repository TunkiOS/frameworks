#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCallRecordType.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macos(12.0), watchos(4.0)) API_UNAVAILABLE(tvos)
@interface INCallRecordTypeResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedCallRecordType:(INCallRecordType)resolvedCallRecordType __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)confirmationRequiredWithCallRecordTypeToConfirm:(INCallRecordType)callRecordTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
