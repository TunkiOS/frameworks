#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class PKRecurringPaymentSummaryItem;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos)
@interface PKRecurringPaymentRequest : NSObject
@property (copy, nonatomic) NSString * _Nonnull paymentDescription;
@property (nonatomic, strong) PKRecurringPaymentSummaryItem * _Nonnull regularBilling;
@property (nonatomic, strong, nullable) PKRecurringPaymentSummaryItem *trialBilling;
@property (copy, nonatomic, nullable) NSString *billingAgreement;
@property (nonatomic, strong) NSURL * _Nonnull managementURL;
@property (nonatomic, strong, nullable) NSURL *tokenNotificationURL;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithPaymentDescription:(nonnull NSString *)paymentDescription regularBilling:(nonnull PKRecurringPaymentSummaryItem *)regularBilling managementURL:(nonnull NSURL *)managementURL __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
