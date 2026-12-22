#pragma once
#include <os/availability.h>
#import <Intents/INCallRecordResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartCallCallRecordToCallBackUnsupportedReason : NSInteger;
typedef enum INStartCallCallRecordToCallBackUnsupportedReason INStartCallCallRecordToCallBackUnsupportedReason;

enum API_AVAILABLE(ios(14.0), macos(12.0), watchos(7.0)) API_UNAVAILABLE(tvos) INStartCallCallRecordToCallBackUnsupportedReason : NSInteger {
    INStartCallCallRecordToCallBackUnsupportedReasonNoMatchingCall = 1
};

API_AVAILABLE(ios(14.0), macos(12.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INStartCallCallRecordToCallBackResolutionResult : INCallRecordResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INStartCallCallRecordToCallBackUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithCallRecordResolutionResult:(nonnull INCallRecordResolutionResult *)callRecordResolutionResult;
@end

#ifdef __cplusplus
}
#endif
