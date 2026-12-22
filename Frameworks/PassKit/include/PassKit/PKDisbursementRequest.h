#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKPaymentRequest.h>

@class PKPaymentSummaryItem;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos)
@interface PKDisbursementRequest : NSObject
@property (copy, nonatomic) NSString * _Nonnull merchantIdentifier;
@property (copy, nonatomic) NSString *regionCode __attribute__((swift_private));
@property (copy, nonatomic) NSArray<PKPaymentNetwork> * _Nonnull supportedNetworks;
@property (assign, nonatomic) PKMerchantCapability merchantCapabilities;
@property (copy, nonatomic) NSArray<PKPaymentSummaryItem *> * _Nonnull summaryItems;
@property (copy, nonatomic) NSString *currencyCode __attribute__((swift_private));
@property (nonatomic, strong) NSArray<PKContactField> * _Nonnull requiredRecipientContactFields;
@property (nonatomic, strong, nullable) PKContact *recipientContact;
@property (copy, nonatomic, nullable) NSArray<NSString *> *supportedRegions __attribute__((swift_private));
@property (copy, nonatomic, nullable) NSData *applicationData;
@property (assign, nonatomic) BOOL isDelegatedRequest API_AVAILABLE(ios(26.4), macos(26.4), visionos(26.4)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic) NSArray<NSString *> * _Nonnull unsupportedPrimaryAccountIdentifiers API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), visionos(27.0));
- (nonnull instancetype)initWithMerchantIdentifier:(nonnull NSString *)merchantIdentifier currencyCode:(nonnull NSString *)currencyCode regionCode:(nonnull NSString *)regionCode supportedNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks merchantCapabilities:(PKMerchantCapability)merchantCapabilities summaryItems:(nonnull NSArray<PKPaymentSummaryItem *> *)summaryItems __attribute__((swift_private));
+ (nonnull NSError *)disbursementContactInvalidErrorWithContactField:(nonnull PKContactField)field localizedDescription:(nullable NSString *)localizedDescription;
+ (nonnull NSError *)disbursementCardUnsupportedError;
@end

#ifdef __cplusplus
}
#endif
