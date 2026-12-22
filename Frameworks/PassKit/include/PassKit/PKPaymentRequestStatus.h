#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKConstants.h>

@class PKShippingMethod;
@class PKPaymentSummaryItem;
@class PKPaymentMerchantSession;
@class PKPaymentTokenContext;
@class PKAutomaticReloadPaymentRequest;
@class PKRecurringPaymentRequest;
@class PKDeferredPaymentRequest;
@class PKPaymentOrderDetails;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0))
@interface PKPaymentAuthorizationResult : NSObject
- (nonnull instancetype)initWithStatus:(PKPaymentAuthorizationStatus)status errors:(nullable NSArray<NSError *> *)errors __attribute__((objc_designated_initializer));
@property (assign, nonatomic) PKPaymentAuthorizationStatus status;
@property (copy, nonatomic, null_resettable) NSArray<NSError *> *errors;
@property (nonatomic, strong, nullable) PKPaymentOrderDetails *orderDetails API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0))
@interface PKPaymentRequestUpdate : NSObject
- (nonnull instancetype)initWithPaymentSummaryItems:(nonnull NSArray<PKPaymentSummaryItem *> *)paymentSummaryItems __attribute__((objc_designated_initializer));
@property (assign, nonatomic) PKPaymentAuthorizationStatus status;
@property (copy, nonatomic) NSArray<PKPaymentSummaryItem *> * _Nonnull paymentSummaryItems;
@property (copy, nonatomic) NSArray<PKShippingMethod *> * _Nonnull shippingMethods API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0));
@property (copy, nonatomic, nullable) NSArray<PKPaymentTokenContext *> *multiTokenContexts API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos);
@property (nonatomic, strong, nullable) PKRecurringPaymentRequest *recurringPaymentRequest API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos);
@property (nonatomic, strong, nullable) PKAutomaticReloadPaymentRequest *automaticReloadPaymentRequest API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos);
@property (nonatomic, strong, nullable) PKDeferredPaymentRequest *deferredPaymentRequest API_AVAILABLE(ios(16.4), macos(13.3)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0))
@interface PKPaymentRequestShippingContactUpdate : PKPaymentRequestUpdate
- (nonnull instancetype)initWithErrors:(nullable NSArray<NSError *> *)errors paymentSummaryItems:(nonnull NSArray<PKPaymentSummaryItem *> *)paymentSummaryItems shippingMethods:(nonnull NSArray<PKShippingMethod *> *)shippingMethods __attribute__((objc_designated_initializer));
@property (copy, nonatomic) NSArray<PKShippingMethod *> * _Nonnull shippingMethods;
@property (copy, nonatomic, null_resettable) NSArray<NSError *> *errors;
@end

API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0))
@interface PKPaymentRequestShippingMethodUpdate : PKPaymentRequestUpdate
@end

API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0))
@interface PKPaymentRequestPaymentMethodUpdate : PKPaymentRequestUpdate
- (nonnull instancetype)initWithErrors:(nullable NSArray<NSError *> *)errors paymentSummaryItems:(nonnull NSArray<PKPaymentSummaryItem *> *)paymentSummaryItems __attribute__((objc_designated_initializer));
@property (copy, nonatomic, null_resettable) NSArray<NSError *> *errors;
@end

API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0))
@interface PKPaymentRequestMerchantSessionUpdate : NSObject
- (nonnull instancetype)initWithStatus:(PKPaymentAuthorizationStatus)status merchantSession:(nullable PKPaymentMerchantSession *)session;
@property (assign, nonatomic) PKPaymentAuthorizationStatus status;
@property (nonatomic, strong, nullable) PKPaymentMerchantSession *session;
@end

API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos)
@interface PKPaymentRequestCouponCodeUpdate : PKPaymentRequestUpdate
- (nonnull instancetype)initWithErrors:(nullable NSArray<NSError *> *)errors paymentSummaryItems:(nonnull NSArray<PKPaymentSummaryItem *> *)paymentSummaryItems shippingMethods:(nonnull NSArray<PKShippingMethod *> *)shippingMethods __attribute__((objc_designated_initializer));
@property (copy, nonatomic, null_resettable) NSArray<NSError *> *errors;
@end

API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos)
@interface PKPaymentOrderDetails : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithOrderTypeIdentifier:(nonnull NSString *)orderTypeIdentifier orderIdentifier:(nonnull NSString *)orderIdentifier webServiceURL:(nonnull NSURL *)webServiceURL authenticationToken:(nonnull NSString *)authenticationToken __attribute__((objc_designated_initializer));
@property (copy, nonatomic) NSString * _Nonnull orderTypeIdentifier;
@property (copy, nonatomic) NSString * _Nonnull orderIdentifier;
@property (copy, nonatomic) NSURL * _Nonnull webServiceURL;
@property (copy, nonatomic) NSString * _Nonnull authenticationToken;
@end

#ifdef __cplusplus
}
#endif
