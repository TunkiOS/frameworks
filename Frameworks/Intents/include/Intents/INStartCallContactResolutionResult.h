#pragma once
#include <os/availability.h>
#import <Intents/INPersonResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartCallContactUnsupportedReason : NSInteger;
typedef enum INStartCallContactUnsupportedReason INStartCallContactUnsupportedReason;

/// Why the contact in a request can't be used.
enum API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos) INStartCallContactUnsupportedReason : NSInteger {
    /// No contact found.
    INStartCallContactUnsupportedReasonNoContactFound = 1,
    /// Multiple contacts unsupported.
    INStartCallContactUnsupportedReasonMultipleContactsUnsupported,
    /// They have no address of that kind.
    INStartCallContactUnsupportedReasonNoHandleForLabel,
    /// Invalid handle.
    INStartCallContactUnsupportedReasonInvalidHandle,
    /// Unsupported mmi ussd.
    INStartCallContactUnsupportedReasonUnsupportedMmiUssd,
    /// No call history for redial.
    INStartCallContactUnsupportedReasonNoCallHistoryForRedial API_DEPRECATED("No longer supported.", ios(13.0, 14.0), watchos(6.0, 7.0)) API_UNAVAILABLE(macos),
    /// No usable handle for redial.
    INStartCallContactUnsupportedReasonNoUsableHandleForRedial,
    /// The user has to sign in in the app.
    INStartCallContactUnsupportedReasonRequiringInAppAuthentication API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
};

/// What an app makes of the contact in a request of one kind.
API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos)
@interface INStartCallContactResolutionResult : INPersonResolutionResult
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INStartCallContactUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithPersonResolutionResult:(nonnull INPersonResolutionResult *)personResolutionResult;
@end

#ifdef __cplusplus
}
#endif
