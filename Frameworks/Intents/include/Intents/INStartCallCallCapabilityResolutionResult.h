#pragma once
#include <os/availability.h>
#import <Intents/INCallCapabilityResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartCallCallCapabilityUnsupportedReason : NSInteger;
typedef enum INStartCallCallCapabilityUnsupportedReason INStartCallCallCapabilityUnsupportedReason;

/// Why the call capability in a request can't be used.
enum API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos) INStartCallCallCapabilityUnsupportedReason : NSInteger {
    /// Video call unsupported.
    INStartCallCallCapabilityUnsupportedReasonVideoCallUnsupported = 1,
    /// Microphone not accessible.
    INStartCallCallCapabilityUnsupportedReasonMicrophoneNotAccessible,
    /// Camera not accessible.
    INStartCallCallCapabilityUnsupportedReasonCameraNotAccessible
};

/// What an app makes of the call capability in a request of one kind.
API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos)
@interface INStartCallCallCapabilityResolutionResult : INCallCapabilityResolutionResult
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INStartCallCallCapabilityUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithCallCapabilityResolutionResult:(nonnull INCallCapabilityResolutionResult *)callCapabilityResolutionResult;
@end

#ifdef __cplusplus
}
#endif
