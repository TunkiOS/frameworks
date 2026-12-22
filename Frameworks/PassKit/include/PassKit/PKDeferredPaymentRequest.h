#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class PKDeferredPaymentSummaryItem;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.3), ios(16.4)) API_UNAVAILABLE(watchos)
@interface PKDeferredPaymentRequest : NSObject
@property (copy, nonatomic) NSString * _Nonnull paymentDescription;
@property (nonatomic, strong) PKDeferredPaymentSummaryItem * _Nonnull deferredBilling;
@property (copy, nonatomic, nullable) NSString *billingAgreement;
@property (nonatomic, strong) NSURL * _Nonnull managementURL;
@property (nonatomic, strong, nullable) NSURL *tokenNotificationURL;
@property (nonatomic, strong, nullable) NSDate *freeCancellationDate;
@property (nonatomic, strong, nullable) NSTimeZone *freeCancellationDateTimeZone;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithPaymentDescription:(nonnull NSString *)paymentDescription deferredBilling:(nonnull PKDeferredPaymentSummaryItem *)deferredBilling managementURL:(nonnull NSURL *)managementURL __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
