#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INRideFeedbackTypeOptions.h>

@class INCurrencyAmount;

#ifdef __cplusplus
extern "C" {
#endif

/// How a ride ended.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INRideCompletionStatus : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// It ended.
+ (nonnull instancetype)completed;
/// It ended, and was paid.
+ (nonnull instancetype)completedWithSettledPaymentAmount:(nonnull INCurrencyAmount *)settledPaymentAmount __attribute__((swift_name("completed(settled:)")));
/// It ended, and has to be paid.
+ (nonnull instancetype)completedWithOutstandingPaymentAmount:(nonnull INCurrencyAmount *)outstandingPaymentAmount __attribute__((swift_name("completed(outstanding:)")));
/// It ended, and the user can say something about it.
+ (nonnull instancetype)completedWithOutstandingFeedbackType:(INRideFeedbackTypeOptions)feedbackType API_AVAILABLE(ios(11.0), watchos(4.0)) __attribute__((swift_name("completed(feedbackType:)")));
/// The company cancelled it.
+ (nonnull instancetype)canceledByService;
/// The user cancelled it.
+ (nonnull instancetype)canceledByUser;
/// The user wasn't there.
+ (nonnull instancetype)canceledMissedPickup;
/// The completion user activity.
@property (readwrite, atomic, strong, nullable) NSUserActivity *completionUserActivity;
/// Whether it ended.
@property (readonly, getter=isCompleted, atomic) BOOL completed;
/// Whether it was cancelled.
@property (readonly, getter=isCanceled, atomic) BOOL canceled;
/// Whether the user wasn't there.
@property (readonly, getter=isMissedPickup, atomic) BOOL missedPickup;
/// The payment amount.
@property (readonly, atomic, strong, nullable) INCurrencyAmount *paymentAmount;
/// The feedback type.
@property (readonly, assign, atomic) INRideFeedbackTypeOptions feedbackType API_AVAILABLE(ios(11.0), watchos(4.0));
/// Whether something is still to be paid or said.
@property (readonly, getter=isOutstanding, atomic) BOOL outstanding;
/// The default tipping options.
@property (readwrite, atomic, strong, nullable) NSSet<INCurrencyAmount *> *defaultTippingOptions API_AVAILABLE(ios(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
