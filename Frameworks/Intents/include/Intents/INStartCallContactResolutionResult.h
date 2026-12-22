#pragma once
#include <os/availability.h>
#import <Intents/INPersonResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartCallContactUnsupportedReason : NSInteger;
typedef enum INStartCallContactUnsupportedReason INStartCallContactUnsupportedReason;

enum API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos) INStartCallContactUnsupportedReason : NSInteger {
    INStartCallContactUnsupportedReasonNoContactFound = 1,
    INStartCallContactUnsupportedReasonMultipleContactsUnsupported,
    INStartCallContactUnsupportedReasonNoHandleForLabel,
    INStartCallContactUnsupportedReasonInvalidHandle,
    INStartCallContactUnsupportedReasonUnsupportedMmiUssd,
    INStartCallContactUnsupportedReasonNoCallHistoryForRedial API_DEPRECATED("No longer supported.", ios(13.0, 14.0), watchos(6.0, 7.0)) API_UNAVAILABLE(macos),
    INStartCallContactUnsupportedReasonNoUsableHandleForRedial,
    INStartCallContactUnsupportedReasonRequiringInAppAuthentication API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
};

API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos)
@interface INStartCallContactResolutionResult : INPersonResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INStartCallContactUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithPersonResolutionResult:(nonnull INPersonResolutionResult *)personResolutionResult;
@end

#ifdef __cplusplus
}
#endif
