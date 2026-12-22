#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INRideFeedbackTypeOptions.h>

@class INCurrencyAmount;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INRideCompletionStatus : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)completed;
+ (nonnull instancetype)completedWithSettledPaymentAmount:(nonnull INCurrencyAmount *)settledPaymentAmount __attribute__((swift_name("completed(settled:)")));
+ (nonnull instancetype)completedWithOutstandingPaymentAmount:(nonnull INCurrencyAmount *)outstandingPaymentAmount __attribute__((swift_name("completed(outstanding:)")));
+ (nonnull instancetype)completedWithOutstandingFeedbackType:(INRideFeedbackTypeOptions)feedbackType API_AVAILABLE(ios(11.0), watchos(4.0)) __attribute__((swift_name("completed(feedbackType:)")));
+ (nonnull instancetype)canceledByService;
+ (nonnull instancetype)canceledByUser;
+ (nonnull instancetype)canceledMissedPickup;
@property (readwrite, atomic, strong, nullable) NSUserActivity *completionUserActivity;
@property (readonly, getter=isCompleted, atomic) BOOL completed;
@property (readonly, getter=isCanceled, atomic) BOOL canceled;
@property (readonly, getter=isMissedPickup, atomic) BOOL missedPickup;
@property (readonly, atomic, strong, nullable) INCurrencyAmount *paymentAmount;
@property (readonly, assign, atomic) INRideFeedbackTypeOptions feedbackType API_AVAILABLE(ios(11.0), watchos(4.0));
@property (readonly, getter=isOutstanding, atomic) BOOL outstanding;
@property (readwrite, atomic, strong, nullable) NSSet<INCurrencyAmount *> *defaultTippingOptions API_AVAILABLE(ios(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
