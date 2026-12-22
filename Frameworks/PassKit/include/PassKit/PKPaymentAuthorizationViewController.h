#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <AppKit/AppKit.h>
#import <PassKit/PKConstants.h>
#import <PassKit/PKPaymentRequest.h>
#import <PassKit/PKPaymentAuthorizationViewControllerDelegate.h>

@class PKPayment;
@class PKContact;
@class PKPaymentMethod;
@class PKShippingMethod;
@class PKPaymentSummaryItem;
@class PKPaymentAuthorizationResult;
@class PKPaymentRequestPaymentMethodUpdate;
@class PKPaymentRequestShippingMethodUpdate;
@class PKPaymentRequestShippingContactUpdate;
@class PKDisbursementRequest;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface PKPaymentAuthorizationViewController : NSViewController
+ (BOOL)canMakePayments;
+ (BOOL)canMakePaymentsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks;
+ (BOOL)canMakePaymentsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks capabilities:(PKMerchantCapability)capabilties API_AVAILABLE(macos(11.0), ios(9.0));
@property (nonatomic, weak, nullable) id<PKPaymentAuthorizationViewControllerDelegate> delegate;
- (nullable instancetype)initWithPaymentRequest:(nonnull PKPaymentRequest *)request __attribute__((objc_designated_initializer));
+ (BOOL)supportsDisbursements API_AVAILABLE(ios(17.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
+ (BOOL)supportsDisbursementsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks __attribute__((swift_name("supportsDisbursements(using:)"))) API_AVAILABLE(ios(17.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
+ (BOOL)supportsDisbursementsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks capabilities:(PKMerchantCapability)capabilities __attribute__((swift_name("supportsDisbursements(using:capabilities:)"))) API_AVAILABLE(ios(17.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithDisbursementRequest:(nonnull PKDisbursementRequest *)request API_AVAILABLE(ios(17.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
