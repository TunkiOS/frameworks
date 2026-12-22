#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INCallRecord;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macos(12.0), watchos(4.0)) API_UNAVAILABLE(tvos)
@interface INCallRecordResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedCallRecord:(nonnull INCallRecord *)resolvedCallRecord __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithCallRecordsToDisambiguate:(nonnull NSArray<INCallRecord *> *)callRecordsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithCallRecordToConfirm:(nullable INCallRecord *)callRecordToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
