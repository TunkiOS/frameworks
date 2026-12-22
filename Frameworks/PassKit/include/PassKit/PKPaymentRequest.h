#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKConstants.h>
#import <PassKit/PKDeferredPaymentSummaryItem.h>
#import <PassKit/PKRecurringPaymentSummaryItem.h>
#import <PassKit/PKPaymentSummaryItem.h>
#import <PassKit/PKShippingMethod.h>
#import <PassKit/PKAutomaticReloadPaymentRequest.h>
#import <PassKit/PKRecurringPaymentRequest.h>
#import <PassKit/PKDeferredPaymentRequest.h>

@class PKContact;
@class PKPaymentTokenContext;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) PKMerchantCapability : NSUInteger;
typedef enum PKMerchantCapability PKMerchantCapability;

enum API_AVAILABLE(macos(11.0), ios(8.0), watchos(3.0)) PKMerchantCapability : NSUInteger {
    PKMerchantCapability3DS __attribute__((swift_name("threeDSecure"))) = 1UL << 0,
    PKMerchantCapabilityEMV __attribute__((swift_name("emv"))) = 1UL << 1,
    PKMerchantCapabilityCredit __attribute__((swift_name("credit"))) API_AVAILABLE(macos(11.0)) = 1UL << 2,
    PKMerchantCapabilityDebit __attribute__((swift_name("debit"))) API_AVAILABLE(macos(11.0)) = 1UL << 3,
    PKMerchantCapabilityInstantFundsOut __attribute__((swift_name("instantFundsOut"))) API_AVAILABLE(macos(14.0)) = 1UL << 7
};
typedef SInt16 PKMerchantCategoryCode __attribute__((swift_wrapper(struct))) __attribute__((swift_private)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0));
extern const PKMerchantCategoryCode PKMerchantCategoryCodeNone API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) PKAddressField : NSUInteger;
typedef enum PKAddressField PKAddressField;

enum API_DEPRECATED("No longer supported.", ios(8.0, 11.0), watchos(3.0, 4.0)) PKAddressField : NSUInteger {
    PKAddressFieldNone = 0UL,
    PKAddressFieldPostalAddress = 1UL << 0,
    PKAddressFieldPhone = 1UL << 1,
    PKAddressFieldEmail = 1UL << 2,
    PKAddressFieldName API_AVAILABLE(macos(11.0)) = 1UL << 3,
    PKAddressFieldAll = (PKAddressFieldPostalAddress | PKAddressFieldPhone | PKAddressFieldEmail | PKAddressFieldName)
};
enum __attribute__((enum_extensibility(open))) PKShippingType : NSUInteger;
typedef enum PKShippingType PKShippingType;

enum API_AVAILABLE(macos(11.0), ios(8.3), watchos(3.0)) PKShippingType : NSUInteger {
    PKShippingTypeShipping,
    PKShippingTypeDelivery,
    PKShippingTypeStorePickup,
    PKShippingTypeServicePickup
};
enum __attribute__((enum_extensibility(open))) PKShippingContactEditingMode : NSUInteger;
typedef enum PKShippingContactEditingMode PKShippingContactEditingMode;

enum API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0)) PKShippingContactEditingMode : NSUInteger {
    PKShippingContactEditingModeAvailable = 1,
    PKShippingContactEditingModeStorePickup,
    PKShippingContactEditingModeEnabled __attribute__((deprecated("No longer supported."))) = PKShippingContactEditingModeAvailable
};
enum __attribute__((enum_extensibility(open))) PKApplePayLaterAvailability : NSInteger;
typedef enum PKApplePayLaterAvailability PKApplePayLaterAvailability;

enum API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0)) PKApplePayLaterAvailability : NSInteger {
    PKApplePayLaterAvailable,
    PKApplePayLaterUnavailableItemIneligible,
    PKApplePayLaterUnavailableRecurringTransaction
};

API_AVAILABLE(macos(11.0), ios(8.0), watchos(3.0))
@interface PKPaymentRequest : NSObject
+ (nonnull NSArray<PKPaymentNetwork> *)availableNetworks API_AVAILABLE(macos(11.0), ios(10.0), watchos(3.0));
+ (nonnull NSError *)paymentContactInvalidErrorWithContactField:(nonnull PKContactField)field localizedDescription:(nullable NSString *)localizedDescription API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0));
+ (nonnull NSError *)paymentShippingAddressInvalidErrorWithKey:(nonnull NSString *)postalAddressKey localizedDescription:(nullable NSString *)localizedDescription API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0));
+ (nonnull NSError *)paymentBillingAddressInvalidErrorWithKey:(nonnull NSString *)postalAddressKey localizedDescription:(nullable NSString *)localizedDescription API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0));
+ (nonnull NSError *)paymentShippingAddressUnserviceableErrorWithLocalizedDescription:(nullable NSString *)localizedDescription API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0));
+ (nonnull NSError *)paymentCouponCodeInvalidErrorWithLocalizedDescription:(nullable NSString *)localizedDescription API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
+ (nonnull NSError *)paymentCouponCodeExpiredErrorWithLocalizedDescription:(nullable NSString *)localizedDescription API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
@property (copy, nonatomic) NSString * _Nonnull merchantIdentifier;
@property (copy, nonatomic, nullable) NSString *attributionIdentifier API_AVAILABLE(ios(26.0));
@property (copy, nonatomic) NSString * _Nonnull countryCode;
@property (copy, nonatomic) NSArray<PKPaymentNetwork> * _Nonnull supportedNetworks;
@property (copy, nonatomic) NSArray<NSString *> * _Nonnull unsupportedPrimaryAccountIdentifiers API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), visionos(27.0));
@property (assign, nonatomic) PKMerchantCapability merchantCapabilities;
@property (assign, nonatomic) BOOL supportsCouponCode API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) NSString *couponCode API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(watchos);
@property (assign, nonatomic) PKMerchantCategoryCode merchantCategoryCode __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0));
@property (copy, nonatomic) NSArray<PKPaymentSummaryItem *> * _Nonnull paymentSummaryItems;
@property (copy, nonatomic) NSString * _Nonnull currencyCode;
@property (nonatomic, strong) NSSet<PKContactField> * _Nonnull requiredBillingContactFields API_AVAILABLE(ios(11.0), macos(11.0), watchos(4.0));
@property (assign, nonatomic) PKAddressField requiredBillingAddressFields API_DEPRECATED("No longer supported.", ios(8.0, 11.0), watchos(2.0, 4.0));
@property (nonatomic, strong, nullable) PKContact *billingContact API_AVAILABLE(ios(9.0), macos(11.0), watchos(3.0));
@property (nonatomic, strong) NSSet<PKContactField> * _Nonnull requiredShippingContactFields API_AVAILABLE(ios(11.0), macos(11.0), watchos(4.0));
@property (assign, nonatomic) PKAddressField requiredShippingAddressFields API_DEPRECATED("No longer supported.", ios(8.0, 11.0), watchos(2.0, 4.0));
@property (nonatomic, strong, nullable) PKContact *shippingContact API_AVAILABLE(ios(9.0), macos(11.0), watchos(3.0));
@property (copy, nonatomic, nullable) NSArray<PKShippingMethod *> *shippingMethods;
@property (assign, nonatomic) PKShippingType shippingType API_AVAILABLE(ios(8.3), macos(11.0), watchos(3.0));
@property (assign, nonatomic) PKShippingContactEditingMode shippingContactEditingMode API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0));
@property (copy, nonatomic, nullable) NSData *applicationData;
@property (copy, nonatomic, nullable) NSSet<NSString *> *supportedCountries API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0));
@property (copy, nonatomic) NSArray<PKPaymentTokenContext *> *multiTokenContexts API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos);
@property (nonatomic, strong, nullable) PKRecurringPaymentRequest *recurringPaymentRequest API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos);
@property (nonatomic, strong, nullable) PKAutomaticReloadPaymentRequest *automaticReloadPaymentRequest API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos);
@property (nonatomic, strong, nullable) PKDeferredPaymentRequest *deferredPaymentRequest API_AVAILABLE(ios(16.4), macos(13.3)) API_UNAVAILABLE(watchos);
@property (assign, nonatomic) PKApplePayLaterAvailability applePayLaterAvailability __attribute__((swift_private)) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0));
@property (assign, nonatomic) BOOL isDelegatedRequest API_AVAILABLE(ios(26.4), macos(26.4), watchos(26.4), visionos(26.4)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
