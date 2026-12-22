#pragma once
#include <os/availability.h>
#import <Intents/INCallCapabilityResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartCallCallCapabilityUnsupportedReason : NSInteger;
typedef enum INStartCallCallCapabilityUnsupportedReason INStartCallCallCapabilityUnsupportedReason;

enum API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos) INStartCallCallCapabilityUnsupportedReason : NSInteger {
    INStartCallCallCapabilityUnsupportedReasonVideoCallUnsupported = 1,
    INStartCallCallCapabilityUnsupportedReasonMicrophoneNotAccessible,
    INStartCallCallCapabilityUnsupportedReasonCameraNotAccessible
};

API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos)
@interface INStartCallCallCapabilityResolutionResult : INCallCapabilityResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INStartCallCallCapabilityUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithCallCapabilityResolutionResult:(nonnull INCallCapabilityResolutionResult *)callCapabilityResolutionResult;
@end

#ifdef __cplusplus
}
#endif
