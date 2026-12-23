#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>

@class INSendRideFeedbackIntentResponse;
@class INCurrencyAmount;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to send ride feedback.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, macos, tvos)
@interface INSendRideFeedbackIntent : INIntent
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one with its ride identifier.
- (nonnull instancetype)initWithRideIdentifier:(nonnull NSString *)rideIdentifier __attribute__((objc_designated_initializer));
/// The ride identifier.
@property (readonly, copy, atomic) NSString * _Nonnull rideIdentifier;
/// The rating.
@property (readwrite, copy, atomic, nullable) NSNumber *rating;
/// The tip.
@property (readwrite, copy, atomic, nullable) INCurrencyAmount *tip;
@end

/// Something that can send ride feedback.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSendRideFeedbackIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSendRideFeedback:(nonnull INSendRideFeedbackIntent *)sendRideFeedbackintent completion:(nonnull void (^)(INSendRideFeedbackIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(sendRideFeedback:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSendRideFeedback:(nonnull INSendRideFeedbackIntent *)sendRideFeedbackIntent completion:(nonnull void (^)(INSendRideFeedbackIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(sendRideFeedback:completion:)")));
@end

#ifdef __cplusplus
}
#endif
