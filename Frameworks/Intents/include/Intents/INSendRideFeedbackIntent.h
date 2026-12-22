#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>

@class INSendRideFeedbackIntentResponse;
@class INCurrencyAmount;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, macos, tvos)
@interface INSendRideFeedbackIntent : INIntent
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithRideIdentifier:(nonnull NSString *)rideIdentifier __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic) NSString * _Nonnull rideIdentifier;
@property (readwrite, copy, atomic, nullable) NSNumber *rating;
@property (readwrite, copy, atomic, nullable) INCurrencyAmount *tip;
@end

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSendRideFeedbackIntentHandling <NSObject>
- (void)handleSendRideFeedback:(nonnull INSendRideFeedbackIntent *)sendRideFeedbackintent completion:(nonnull void (^)(INSendRideFeedbackIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(sendRideFeedback:completion:)")));
@optional
- (void)confirmSendRideFeedback:(nonnull INSendRideFeedbackIntent *)sendRideFeedbackIntent completion:(nonnull void (^)(INSendRideFeedbackIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(sendRideFeedback:completion:)")));
@end

#ifdef __cplusplus
}
#endif
