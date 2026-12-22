#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <PassKit/PKConstants.h>
#import <PassKit/PKPaymentRequest.h>

@class NSWindow;
@class PKPayment;
@class PKContact;
@class PKPaymentMethod;
@class PKShippingMethod;
@class PKPaymentSummaryItem;
@class PKPaymentAuthorizationResult;
@class PKPaymentAuthorizationController;
@class PKPaymentRequestPaymentMethodUpdate;
@class PKPaymentRequestCouponCodeUpdate;
@class PKPaymentRequestShippingMethodUpdate;
@class PKPaymentRequestShippingContactUpdate;
@class PKPaymentRequestMerchantSessionUpdate;
@class PKDisbursementRequest;

@protocol PKPaymentAuthorizationControllerDelegate <NSObject>
- (void)paymentAuthorizationControllerDidFinish:(nonnull PKPaymentAuthorizationController *)controller __attribute__((swift_attr("@MainActor")));
@optional
- (void)paymentAuthorizationController:(nonnull PKPaymentAuthorizationController *)controller didAuthorizePayment:(nonnull PKPayment *)payment handler:(nonnull void (^)(PKPaymentAuthorizationResult * _Nonnull))completion API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0)) __attribute__((swift_attr("@MainActor")));
- (void)paymentAuthorizationController:(nonnull PKPaymentAuthorizationController *)controller didAuthorizePayment:(nonnull PKPayment *)payment completion:(nonnull void (^)(PKPaymentAuthorizationStatus))completion API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.0, 4.0));
- (void)paymentAuthorizationControllerWillAuthorizePayment:(nonnull PKPaymentAuthorizationController *)controller __attribute__((swift_attr("@MainActor")));
- (void)paymentAuthorizationController:(nonnull PKPaymentAuthorizationController *)controller didRequestMerchantSessionUpdate:(nonnull void (^)(PKPaymentRequestMerchantSessionUpdate * _Nonnull))handler API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0)) __attribute__((swift_async_name("paymentAuthorizationControllerDidRequestMerchantSessionUpdate(controller:)"))) __attribute__((swift_attr("@MainActor")));
- (void)paymentAuthorizationController:(nonnull PKPaymentAuthorizationController *)controller didChangeCouponCode:(nonnull NSString *)couponCode handler:(nonnull void (^)(PKPaymentRequestCouponCodeUpdate * _Nonnull))completion API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos) __attribute__((swift_attr("@MainActor")));
- (void)paymentAuthorizationController:(nonnull PKPaymentAuthorizationController *)controller didSelectShippingMethod:(nonnull PKShippingMethod *)shippingMethod handler:(nonnull void (^)(PKPaymentRequestShippingMethodUpdate * _Nonnull))completion API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0)) __attribute__((swift_attr("@MainActor")));
- (void)paymentAuthorizationController:(nonnull PKPaymentAuthorizationController *)controller didSelectShippingContact:(nonnull PKContact *)contact handler:(nonnull void (^)(PKPaymentRequestShippingContactUpdate * _Nonnull))completion API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0)) __attribute__((swift_attr("@MainActor")));
- (void)paymentAuthorizationController:(nonnull PKPaymentAuthorizationController *)controller didSelectPaymentMethod:(nonnull PKPaymentMethod *)paymentMethod handler:(nonnull void (^)(PKPaymentRequestPaymentMethodUpdate * _Nonnull))completion API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0)) __attribute__((swift_attr("@MainActor")));
- (void)paymentAuthorizationController:(nonnull PKPaymentAuthorizationController *)controller didSelectShippingMethod:(nonnull PKShippingMethod *)shippingMethod completion:(nonnull void (^)(PKPaymentAuthorizationStatus, NSArray<PKPaymentSummaryItem *> * _Nonnull))completion API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.0, 4.0));
- (void)paymentAuthorizationController:(nonnull PKPaymentAuthorizationController *)controller didSelectShippingContact:(nonnull PKContact *)contact completion:(nonnull void (^)(PKPaymentAuthorizationStatus, NSArray<PKShippingMethod *> * _Nonnull __strong, NSArray<PKPaymentSummaryItem *> * _Nonnull))completion API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.0, 4.0));
- (void)paymentAuthorizationController:(nonnull PKPaymentAuthorizationController *)controller didSelectPaymentMethod:(nonnull PKPaymentMethod *)paymentMethod completion:(nonnull void (^)(NSArray<PKPaymentSummaryItem *> * _Nonnull))completion API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.0, 4.0));
@required
- (nullable NSWindow *)presentationWindowForPaymentAuthorizationController:(nonnull PKPaymentAuthorizationController *)controller API_AVAILABLE(macos(11.0));
@end

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface PKPaymentAuthorizationController : NSObject
+ (BOOL)canMakePayments;
+ (BOOL)canMakePaymentsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks;
+ (BOOL)canMakePaymentsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks capabilities:(PKMerchantCapability)capabilties;
@property (nonatomic, weak, nullable) id<PKPaymentAuthorizationControllerDelegate> delegate;
- (nonnull instancetype)initWithPaymentRequest:(nonnull PKPaymentRequest *)request __attribute__((objc_designated_initializer));
- (void)presentWithCompletion:(nullable void (^)(BOOL))completion;
- (void)dismissWithCompletion:(nullable void (^)(void))completion;
+ (BOOL)supportsDisbursements API_AVAILABLE(ios(17.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
+ (BOOL)supportsDisbursementsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks __attribute__((swift_name("supportsDisbursements(using:)"))) API_AVAILABLE(ios(17.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
+ (BOOL)supportsDisbursementsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks capabilities:(PKMerchantCapability)capabilties __attribute__((swift_name("supportsDisbursements(using:capabilities:)"))) API_AVAILABLE(ios(17.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithDisbursementRequest:(nonnull PKDisbursementRequest *)request API_AVAILABLE(ios(17.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
