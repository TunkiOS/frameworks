#pragma once
#include <os/availability.h>
#import <Intents/INCallRecordResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartCallCallRecordToCallBackUnsupportedReason : NSInteger;
typedef enum INStartCallCallRecordToCallBackUnsupportedReason INStartCallCallRecordToCallBackUnsupportedReason;

/// Why the call record to call back in a request can't be used.
enum API_AVAILABLE(ios(14.0), macos(12.0), watchos(7.0)) API_UNAVAILABLE(tvos) INStartCallCallRecordToCallBackUnsupportedReason : NSInteger {
    /// No matching call.
    INStartCallCallRecordToCallBackUnsupportedReasonNoMatchingCall = 1
};

/// What an app makes of the call record to call back in a request of one kind.
API_AVAILABLE(ios(14.0), macos(12.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INStartCallCallRecordToCallBackResolutionResult : INCallRecordResolutionResult
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INStartCallCallRecordToCallBackUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithCallRecordResolutionResult:(nonnull INCallRecordResolutionResult *)callRecordResolutionResult;
@end

#ifdef __cplusplus
}
#endif
