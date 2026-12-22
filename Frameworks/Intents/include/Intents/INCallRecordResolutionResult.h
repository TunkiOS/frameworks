#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INCallRecord;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the call record in a request.
API_AVAILABLE(ios(11.0), macos(12.0), watchos(4.0)) API_UNAVAILABLE(tvos)
@interface INCallRecordResolutionResult : INIntentResolutionResult
/// It is this call record.
+ (nonnull instancetype)successWithResolvedCallRecord:(nonnull INCallRecord *)resolvedCallRecord __attribute__((swift_name("success(with:)")));
/// It can be any of these call records. The user is asked which.
+ (nonnull instancetype)disambiguationWithCallRecordsToDisambiguate:(nonnull NSArray<INCallRecord *> *)callRecordsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this call record. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithCallRecordToConfirm:(nullable INCallRecord *)callRecordToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
