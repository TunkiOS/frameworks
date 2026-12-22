#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <PassKit/PKConstants.h>
#import <PassKit/PKPaymentRequest.h>

@class PKPayment;
@class PKContact;
@class PKPaymentMethod;
@class PKShippingMethod;
@class PKPaymentSummaryItem;
@class PKPaymentAuthorizationResult;
@class PKPaymentRequestPaymentMethodUpdate;
@class PKPaymentRequestCouponCodeUpdate;
@class PKPaymentAuthorizationViewController;
@class PKPaymentRequestShippingMethodUpdate;
@class PKPaymentRequestShippingContactUpdate;
@class PKPaymentRequestMerchantSessionUpdate;

@protocol PKPaymentAuthorizationViewControllerDelegate <NSObject>
- (void)paymentAuthorizationViewControllerDidFinish:(nonnull PKPaymentAuthorizationViewController *)controller;
@optional
- (void)paymentAuthorizationViewController:(nonnull PKPaymentAuthorizationViewController *)controller didAuthorizePayment:(nonnull PKPayment *)payment handler:(nonnull void (^)(PKPaymentAuthorizationResult * _Nonnull))completion API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0));
- (void)paymentAuthorizationViewControllerWillAuthorizePayment:(nonnull PKPaymentAuthorizationViewController *)controller API_AVAILABLE(macos(11.0), ios(8.3), watchos(3.0));
- (void)paymentAuthorizationViewController:(nonnull PKPaymentAuthorizationViewController *)controller didRequestMerchantSessionUpdate:(nonnull void (^)(PKPaymentRequestMerchantSessionUpdate * _Nonnull))handler API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0)) __attribute__((swift_async_name("paymentAuthorizationViewControllerDidRequestMerchantSessionUpdate(controller:)")));
- (void)paymentAuthorizationViewController:(nonnull PKPaymentAuthorizationViewController *)controller didChangeCouponCode:(nonnull NSString *)couponCode handler:(nonnull void (^)(PKPaymentRequestCouponCodeUpdate * _Nonnull))completion API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos);
- (void)paymentAuthorizationViewController:(nonnull PKPaymentAuthorizationViewController *)controller didSelectShippingMethod:(nonnull PKShippingMethod *)shippingMethod handler:(nonnull void (^)(PKPaymentRequestShippingMethodUpdate * _Nonnull))completion API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0));
- (void)paymentAuthorizationViewController:(nonnull PKPaymentAuthorizationViewController *)controller didSelectShippingContact:(nonnull PKContact *)contact handler:(nonnull void (^)(PKPaymentRequestShippingContactUpdate * _Nonnull))completion API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0));
- (void)paymentAuthorizationViewController:(nonnull PKPaymentAuthorizationViewController *)controller didSelectPaymentMethod:(nonnull PKPaymentMethod *)paymentMethod handler:(nonnull void (^)(PKPaymentRequestPaymentMethodUpdate * _Nonnull))completion API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0));
- (void)paymentAuthorizationViewController:(nonnull PKPaymentAuthorizationViewController *)controller didAuthorizePayment:(nonnull PKPayment *)payment completion:(nonnull void (^)(PKPaymentAuthorizationStatus))completion API_DEPRECATED("No longer supported.", ios(8.0, 11.0));
- (void)paymentAuthorizationViewController:(nonnull PKPaymentAuthorizationViewController *)controller didSelectShippingMethod:(nonnull PKShippingMethod *)shippingMethod completion:(nonnull void (^)(PKPaymentAuthorizationStatus, NSArray<PKPaymentSummaryItem *> * _Nonnull))completion API_DEPRECATED("No longer supported.", ios(8.0, 11.0));
- (void)paymentAuthorizationViewController:(nonnull PKPaymentAuthorizationViewController *)controller didSelectShippingContact:(nonnull PKContact *)contact completion:(nonnull void (^)(PKPaymentAuthorizationStatus, NSArray<PKShippingMethod *> * _Nonnull __strong, NSArray<PKPaymentSummaryItem *> * _Nonnull))completion API_DEPRECATED("No longer supported.", ios(9.0, 11.0));
- (void)paymentAuthorizationViewController:(nonnull PKPaymentAuthorizationViewController *)controller didSelectPaymentMethod:(nonnull PKPaymentMethod *)paymentMethod completion:(nonnull void (^)(NSArray<PKPaymentSummaryItem *> * _Nonnull))completion API_DEPRECATED("No longer supported.", ios(9.0, 11.0));
@end
