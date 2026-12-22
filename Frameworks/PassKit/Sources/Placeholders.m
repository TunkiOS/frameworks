// Placeholder bodies for what PassKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <PassKit/PassKit.h>
#import <PassKit/PKAddCarKeyPassConfiguration.h>
#import <PassKit/PKAddIdentityDocumentConfiguration.h>
#import <PassKit/PKAddPassButton.h>
#import <PassKit/PKAddPassesViewController.h>
#import <PassKit/PKAddPaymentPassRequest.h>
#import <PassKit/PKAddPaymentPassViewController.h>
#import <PassKit/PKAddSecureElementPassConfiguration.h>
#import <PassKit/PKAddSecureElementPassViewController.h>
#import <PassKit/PKAddShareablePassConfiguration.h>
#import <PassKit/PKAutomaticReloadPaymentRequest.h>
#import <PassKit/PKAutomaticReloadPaymentSummaryItem.h>
#import <PassKit/PKBarcodeEventMetadataRequest.h>
#import <PassKit/PKConstants.h>
#import <PassKit/PKContact.h>
#import <PassKit/PKDateComponentsRange.h>
#import <PassKit/PKDeferredPaymentRequest.h>
#import <PassKit/PKDeferredPaymentSummaryItem.h>
#import <PassKit/PKDisbursementRequest.h>
#import <PassKit/PKDisbursementSummaryItem.h>
#import <PassKit/PKError.h>
#import <PassKit/PKIdentityAuthorizationController.h>
#import <PassKit/PKIdentityButton.h>
#import <PassKit/PKIdentityDocument.h>
#import <PassKit/PKIdentityDocumentDescriptor.h>
#import <PassKit/PKIdentityElement.h>
#import <PassKit/PKIdentityError.h>
#import <PassKit/PKIdentityIntentToStore.h>
#import <PassKit/PKIdentityRequest.h>
#import <PassKit/PKInstantFundsOutFeeSummaryItem.h>
#import <PassKit/PKIssuerProvisioningExtensionAuthorizationProviding.h>
#import <PassKit/PKIssuerProvisioningExtensionHandler.h>
#import <PassKit/PKIssuerProvisioningExtensionPassEntry.h>
#import <PassKit/PKIssuerProvisioningExtensionPaymentPassEntry.h>
#import <PassKit/PKIssuerProvisioningExtensionStatus.h>
#import <PassKit/PKLabeledValue.h>
#import <PassKit/PKObject.h>
#import <PassKit/PKPass.h>
#import <PassKit/PKPassLibrary.h>
#import <PassKit/PKPassRelevantDate.h>
#import <PassKit/PKPass_Types.h>
#import <PassKit/PKPayLaterValidator.h>
#import <PassKit/PKPayLaterView.h>
#import <PassKit/PKPayment.h>
#import <PassKit/PKPaymentAuthorizationController.h>
#import <PassKit/PKPaymentAuthorizationViewController.h>
#import <PassKit/PKPaymentAuthorizationViewControllerDelegate.h>
#import <PassKit/PKPaymentButton.h>
#import <PassKit/PKPaymentInformationEventExtension.h>
#import <PassKit/PKPaymentMerchantSession.h>
#import <PassKit/PKPaymentMethod.h>
#import <PassKit/PKPaymentPass.h>
#import <PassKit/PKPaymentRequest.h>
#import <PassKit/PKPaymentRequestStatus.h>
#import <PassKit/PKPaymentSummaryItem.h>
#import <PassKit/PKPaymentToken.h>
#import <PassKit/PKPaymentTokenContext.h>
#import <PassKit/PKRecurringPaymentRequest.h>
#import <PassKit/PKRecurringPaymentSummaryItem.h>
#import <PassKit/PKSecureElementPass.h>
#import <PassKit/PKShareSecureElementPassViewController.h>
#import <PassKit/PKShippingMethod.h>
#import <PassKit/PKStoredValuePassBalance.h>
#import <PassKit/PKStoredValuePassProperties.h>
#import <PassKit/PKSuicaPassProperties.h>
#import <PassKit/PKTransitPassProperties.h>
#import <PassKit/PKVehicleConnectionSession.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Contacts\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "PassKit: %s is not implemented\n", name);
    abort();
}


@implementation PKAddCarKeyPassConfiguration
- (nonnull instancetype)init { Stop(__func__); }
- (NSString *)password { Stop(__func__); }
- (void)setPassword:(NSString *)value { Stop(__func__); }
- (PKRadioTechnology)supportedRadioTechnologies { Stop(__func__); }
- (void)setSupportedRadioTechnologies:(PKRadioTechnology)value { Stop(__func__); }
- (NSString *)manufacturerIdentifier { Stop(__func__); }
- (void)setManufacturerIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)provisioningTemplateIdentifier { Stop(__func__); }
- (void)setProvisioningTemplateIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)productPlanIdentifier { Stop(__func__); }
- (void)setProductPlanIdentifier:(NSString *)value { Stop(__func__); }
@end

@implementation PKAddIdentityDocumentConfiguration
+ (void)configurationForMetadata:(PKIdentityDocumentMetadata * _Nonnull)metadata completion:(void (^ _Nonnull)(PKAddIdentityDocumentConfiguration * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (PKIdentityDocumentMetadata *)metadata { Stop(__func__); }
@end

@implementation PKAddIdentityDocumentMetadata
- (nonnull instancetype)initWithProvisioningCredentialIdentifier:(NSString * _Nonnull)credentialIdentifier sharingInstanceIdentifier:(NSString * _Nonnull)sharingInstanceIdentifier cardTemplateIdentifier:(NSString * _Nonnull)templateIdentifier issuingCountryCode:(NSString * _Nonnull)issuingCountryCode documentType:(PKAddIdentityDocumentType)documentType preview:(PKAddPassMetadataPreview * _Nonnull)preview { Stop(__func__); }
- (PKAddPassMetadataPreview *)preview { Stop(__func__); }
@end

@implementation PKAddPassMetadataPreview
- (nonnull instancetype)initWithPassThumbnail:(nonnull CGImageRef)passThumbnail localizedDescription:(nonnull NSString *)description { Stop(__func__); }
+ (nonnull instancetype)previewWithPassThumbnail:(nonnull CGImageRef)passThumbnail localizedDescription:(nonnull NSString *)description { Stop(__func__); }
- (CGImageRef)passThumbnailImage { Stop(__func__); }
- (NSString *)localizedDescription { Stop(__func__); }
@end

@implementation PKAddPaymentPassRequest
- (nonnull instancetype)init { Stop(__func__); }
- (NSData *)encryptedPassData { Stop(__func__); }
- (void)setEncryptedPassData:(NSData *)value { Stop(__func__); }
- (NSData *)activationData { Stop(__func__); }
- (void)setActivationData:(NSData *)value { Stop(__func__); }
- (NSData *)ephemeralPublicKey { Stop(__func__); }
- (void)setEphemeralPublicKey:(NSData *)value { Stop(__func__); }
- (NSData *)wrappedKey { Stop(__func__); }
- (void)setWrappedKey:(NSData *)value { Stop(__func__); }
@end

@implementation PKAddPaymentPassRequestConfiguration
- (nullable instancetype)initWithEncryptionScheme:(nonnull PKEncryptionScheme)encryptionScheme { Stop(__func__); }
- (PKEncryptionScheme)encryptionScheme { Stop(__func__); }
- (PKAddPaymentPassStyle)style { Stop(__func__); }
- (void)setStyle:(PKAddPaymentPassStyle)value { Stop(__func__); }
- (NSString *)cardholderName { Stop(__func__); }
- (void)setCardholderName:(NSString *)value { Stop(__func__); }
- (NSString *)primaryAccountSuffix { Stop(__func__); }
- (void)setPrimaryAccountSuffix:(NSString *)value { Stop(__func__); }
- (NSArray<PKLabeledValue *> *)cardDetails { Stop(__func__); }
- (void)setCardDetails:(NSArray<PKLabeledValue *> *)value { Stop(__func__); }
- (NSString *)localizedDescription { Stop(__func__); }
- (void)setLocalizedDescription:(NSString *)value { Stop(__func__); }
- (NSString *)primaryAccountIdentifier { Stop(__func__); }
- (void)setPrimaryAccountIdentifier:(NSString *)value { Stop(__func__); }
- (PKPaymentNetwork)paymentNetwork { Stop(__func__); }
- (void)setPaymentNetwork:(PKPaymentNetwork)value { Stop(__func__); }
- (NSSet<NSString *> *)productIdentifiers { Stop(__func__); }
- (void)setProductIdentifiers:(NSSet<NSString *> *)value { Stop(__func__); }
- (BOOL)requiresFelicaSecureElement { Stop(__func__); }
- (void)setRequiresFelicaSecureElement:(BOOL)value { Stop(__func__); }
@end

@implementation PKAddSecureElementPassConfiguration
- (NSString *)issuerIdentifier { Stop(__func__); }
- (void)setIssuerIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)localizedDescription { Stop(__func__); }
- (void)setLocalizedDescription:(NSString *)value { Stop(__func__); }
@end

@implementation PKAddShareablePassConfiguration
+ (void)configurationForPassMetadata:(nonnull NSArray<PKShareablePassMetadata *> *)passMetadata provisioningPolicyIdentifier:(nonnull NSString *)provisioningPolicyIdentifier primaryAction:(PKAddShareablePassConfigurationPrimaryAction)action completion:(nonnull void (^)(PKAddShareablePassConfiguration * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
+ (void)configurationForPassMetadata:(nonnull NSArray<PKShareablePassMetadata *> *)passMetadata primaryAction:(PKAddShareablePassConfigurationPrimaryAction)action completion:(nonnull void (^)(PKAddShareablePassConfiguration * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (PKAddShareablePassConfigurationPrimaryAction)primaryAction { Stop(__func__); }
- (NSArray<PKShareablePassMetadata *> *)credentialsMetadata { Stop(__func__); }
- (NSString *)provisioningPolicyIdentifier { Stop(__func__); }
@end

@implementation PKAutomaticReloadPaymentRequest
- (NSString *)paymentDescription { Stop(__func__); }
- (void)setPaymentDescription:(NSString *)value { Stop(__func__); }
- (PKAutomaticReloadPaymentSummaryItem *)automaticReloadBilling { Stop(__func__); }
- (void)setAutomaticReloadBilling:(PKAutomaticReloadPaymentSummaryItem *)value { Stop(__func__); }
- (NSString *)billingAgreement { Stop(__func__); }
- (void)setBillingAgreement:(NSString *)value { Stop(__func__); }
- (NSURL *)managementURL { Stop(__func__); }
- (void)setManagementURL:(NSURL *)value { Stop(__func__); }
- (NSURL *)tokenNotificationURL { Stop(__func__); }
- (void)setTokenNotificationURL:(NSURL *)value { Stop(__func__); }
- (nonnull instancetype)initWithPaymentDescription:(nonnull NSString *)paymentDescription automaticReloadBilling:(nonnull PKAutomaticReloadPaymentSummaryItem *)automaticReloadBilling managementURL:(nonnull NSURL *)managementURL { Stop(__func__); }
@end

@implementation PKAutomaticReloadPaymentSummaryItem
- (NSDecimalNumber *)thresholdAmount { Stop(__func__); }
- (void)setThresholdAmount:(NSDecimalNumber *)value { Stop(__func__); }
@end

@implementation PKBarcodeEventConfigurationRequest
- (NSString *)deviceAccountIdentifier { Stop(__func__); }
- (NSData *)configurationData { Stop(__func__); }
- (PKBarcodeEventConfigurationDataType)configurationDataType { Stop(__func__); }
@end

@implementation PKBarcodeEventMetadataRequest
- (NSString *)deviceAccountIdentifier { Stop(__func__); }
- (NSString *)lastUsedBarcodeIdentifier { Stop(__func__); }
@end

@implementation PKBarcodeEventMetadataResponse
- (nonnull instancetype)initWithPaymentInformation:(nonnull NSData *)paymentInformation { Stop(__func__); }
- (NSData *)paymentInformation { Stop(__func__); }
- (void)setPaymentInformation:(NSData *)value { Stop(__func__); }
@end

@implementation PKBarcodeEventSignatureRequest
- (NSString *)deviceAccountIdentifier { Stop(__func__); }
- (NSString *)transactionIdentifier { Stop(__func__); }
- (NSString *)barcodeIdentifier { Stop(__func__); }
- (NSString *)rawMerchantName { Stop(__func__); }
- (NSString *)merchantName { Stop(__func__); }
- (NSDate *)transactionDate { Stop(__func__); }
- (NSString *)currencyCode { Stop(__func__); }
- (NSNumber *)amount { Stop(__func__); }
- (NSString *)transactionStatus { Stop(__func__); }
- (NSData *)partialSignature { Stop(__func__); }
@end

@implementation PKBarcodeEventSignatureResponse
- (nonnull instancetype)initWithSignedData:(nonnull NSData *)signedData { Stop(__func__); }
- (NSData *)signedData { Stop(__func__); }
- (void)setSignedData:(NSData *)value { Stop(__func__); }
@end

@implementation PKContact
- (NSPersonNameComponents *)name { Stop(__func__); }
- (void)setName:(NSPersonNameComponents *)value { Stop(__func__); }
- (CNPostalAddress *)postalAddress { Stop(__func__); }
- (void)setPostalAddress:(CNPostalAddress *)value { Stop(__func__); }
- (CNPhoneNumber *)phoneNumber { Stop(__func__); }
- (void)setPhoneNumber:(CNPhoneNumber *)value { Stop(__func__); }
- (NSString *)emailAddress { Stop(__func__); }
- (void)setEmailAddress:(NSString *)value { Stop(__func__); }
- (NSString *)supplementarySubLocality { Stop(__func__); }
- (void)setSupplementarySubLocality:(NSString *)value { Stop(__func__); }
@end

@implementation PKDateComponentsRange
- (nullable instancetype)initWithStartDateComponents:(nonnull NSDateComponents *)startDateComponents endDateComponents:(nonnull NSDateComponents *)endDateComponents { Stop(__func__); }
- (NSDateComponents *)startDateComponents { Stop(__func__); }
- (NSDateComponents *)endDateComponents { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation PKDeferredPaymentRequest
- (NSString *)paymentDescription { Stop(__func__); }
- (void)setPaymentDescription:(NSString *)value { Stop(__func__); }
- (PKDeferredPaymentSummaryItem *)deferredBilling { Stop(__func__); }
- (void)setDeferredBilling:(PKDeferredPaymentSummaryItem *)value { Stop(__func__); }
- (NSString *)billingAgreement { Stop(__func__); }
- (void)setBillingAgreement:(NSString *)value { Stop(__func__); }
- (NSURL *)managementURL { Stop(__func__); }
- (void)setManagementURL:(NSURL *)value { Stop(__func__); }
- (NSURL *)tokenNotificationURL { Stop(__func__); }
- (void)setTokenNotificationURL:(NSURL *)value { Stop(__func__); }
- (NSDate *)freeCancellationDate { Stop(__func__); }
- (void)setFreeCancellationDate:(NSDate *)value { Stop(__func__); }
- (NSTimeZone *)freeCancellationDateTimeZone { Stop(__func__); }
- (void)setFreeCancellationDateTimeZone:(NSTimeZone *)value { Stop(__func__); }
- (nonnull instancetype)initWithPaymentDescription:(nonnull NSString *)paymentDescription deferredBilling:(nonnull PKDeferredPaymentSummaryItem *)deferredBilling managementURL:(nonnull NSURL *)managementURL { Stop(__func__); }
@end

@implementation PKDeferredPaymentSummaryItem
- (NSDate *)deferredDate { Stop(__func__); }
- (void)setDeferredDate:(NSDate *)value { Stop(__func__); }
@end

@implementation PKDisbursementRequest
- (NSString *)merchantIdentifier { Stop(__func__); }
- (void)setMerchantIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)regionCode { Stop(__func__); }
- (void)setRegionCode:(NSString *)value { Stop(__func__); }
- (NSArray<PKPaymentNetwork> *)supportedNetworks { Stop(__func__); }
- (void)setSupportedNetworks:(NSArray<PKPaymentNetwork> *)value { Stop(__func__); }
- (PKMerchantCapability)merchantCapabilities { Stop(__func__); }
- (void)setMerchantCapabilities:(PKMerchantCapability)value { Stop(__func__); }
- (NSArray<PKPaymentSummaryItem *> *)summaryItems { Stop(__func__); }
- (void)setSummaryItems:(NSArray<PKPaymentSummaryItem *> *)value { Stop(__func__); }
- (NSString *)currencyCode { Stop(__func__); }
- (void)setCurrencyCode:(NSString *)value { Stop(__func__); }
- (NSArray<PKContactField> *)requiredRecipientContactFields { Stop(__func__); }
- (void)setRequiredRecipientContactFields:(NSArray<PKContactField> *)value { Stop(__func__); }
- (PKContact *)recipientContact { Stop(__func__); }
- (void)setRecipientContact:(PKContact *)value { Stop(__func__); }
- (NSArray<NSString *> *)supportedRegions { Stop(__func__); }
- (void)setSupportedRegions:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSData *)applicationData { Stop(__func__); }
- (void)setApplicationData:(NSData *)value { Stop(__func__); }
- (BOOL)isDelegatedRequest { Stop(__func__); }
- (void)setIsDelegatedRequest:(BOOL)value { Stop(__func__); }
- (NSArray<NSString *> *)unsupportedPrimaryAccountIdentifiers { Stop(__func__); }
- (void)setUnsupportedPrimaryAccountIdentifiers:(NSArray<NSString *> *)value { Stop(__func__); }
- (nonnull instancetype)initWithMerchantIdentifier:(nonnull NSString *)merchantIdentifier currencyCode:(nonnull NSString *)currencyCode regionCode:(nonnull NSString *)regionCode supportedNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks merchantCapabilities:(PKMerchantCapability)merchantCapabilities summaryItems:(nonnull NSArray<PKPaymentSummaryItem *> *)summaryItems { Stop(__func__); }
+ (nonnull NSError *)disbursementContactInvalidErrorWithContactField:(nonnull PKContactField)field localizedDescription:(nullable NSString *)localizedDescription { Stop(__func__); }
+ (nonnull NSError *)disbursementCardUnsupportedError { Stop(__func__); }
@end

@implementation PKDisbursementSummaryItem
@end

@implementation PKIdentityDocumentMetadata
- (NSString *)credentialIdentifier { Stop(__func__); }
- (NSString *)sharingInstanceIdentifier { Stop(__func__); }
- (NSString *)cardTemplateIdentifier { Stop(__func__); }
- (NSString *)cardConfigurationIdentifier { Stop(__func__); }
- (NSString *)serverEnvironmentIdentifier { Stop(__func__); }
- (void)setServerEnvironmentIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)issuingCountryCode { Stop(__func__); }
- (PKAddIdentityDocumentType)documentType { Stop(__func__); }
@end

@implementation PKInstantFundsOutFeeSummaryItem
@end

@implementation PKIssuerProvisioningExtensionPassEntry
- (NSString *)identifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (CGImageRef)art { Stop(__func__); }
@end

@implementation PKIssuerProvisioningExtensionPaymentPassEntry
- (nullable instancetype)initWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title art:(nonnull CGImageRef)art addRequestConfiguration:(nonnull PKAddPaymentPassRequestConfiguration *)configuration { Stop(__func__); }
- (PKAddPaymentPassRequestConfiguration *)addRequestConfiguration { Stop(__func__); }
@end

@implementation PKIssuerProvisioningExtensionStatus
- (nonnull instancetype)init { Stop(__func__); }
- (BOOL)requiresAuthentication { Stop(__func__); }
- (void)setRequiresAuthentication:(BOOL)value { Stop(__func__); }
- (BOOL)passEntriesAvailable { Stop(__func__); }
- (void)setPassEntriesAvailable:(BOOL)value { Stop(__func__); }
- (BOOL)remotePassEntriesAvailable { Stop(__func__); }
- (void)setRemotePassEntriesAvailable:(BOOL)value { Stop(__func__); }
@end

@implementation PKJapanIndividualNumberCardMetadata
- (nonnull instancetype)initWithProvisioningCredentialIdentifier:(NSString * _Nonnull)credentialIdentifier sharingInstanceIdentifier:(NSString * _Nonnull)sharingInstanceIdentifier cardTemplateIdentifier:(NSString * _Nonnull)templateIdentifier preview:(PKAddPassMetadataPreview * _Nonnull)preview { Stop(__func__); }
- (nonnull instancetype)initWithProvisioningCredentialIdentifier:(NSString * _Nonnull)credentialIdentifier sharingInstanceIdentifier:(NSString * _Nonnull)sharingInstanceIdentifier cardConfigurationIdentifier:(NSString * _Nonnull)cardConfigurationIdentifier preview:(PKAddPassMetadataPreview * _Nonnull)preview { Stop(__func__); }
- (NSString *)authenticationPassword { Stop(__func__); }
- (void)setAuthenticationPassword:(NSString *)value { Stop(__func__); }
- (NSString *)signingPassword { Stop(__func__); }
- (void)setSigningPassword:(NSString *)value { Stop(__func__); }
- (PKAddPassMetadataPreview *)preview { Stop(__func__); }
- (void)setPreview:(PKAddPassMetadataPreview *)value { Stop(__func__); }
@end

@implementation PKLabeledValue
- (nonnull instancetype)initWithLabel:(nonnull NSString *)label value:(nonnull NSString *)value { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (NSString *)value { Stop(__func__); }
@end

@implementation PKObject
@end

@implementation PKPass
- (nullable instancetype)initWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (PKPassType)passType { Stop(__func__); }
- (PKPaymentPass *)paymentPass { Stop(__func__); }
- (PKSecureElementPass *)secureElementPass { Stop(__func__); }
- (NSString *)serialNumber { Stop(__func__); }
- (NSString *)passTypeIdentifier { Stop(__func__); }
- (NSURL *)webServiceURL { Stop(__func__); }
- (NSString *)authenticationToken { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
- (NSString *)localizedDescription { Stop(__func__); }
- (NSString *)organizationName { Stop(__func__); }
- (NSDate *)relevantDate { Stop(__func__); }
- (NSArray<PKPassRelevantDate *> *)relevantDates { Stop(__func__); }
- (NSDictionary *)userInfo { Stop(__func__); }
- (NSURL *)passURL { Stop(__func__); }
- (BOOL)isRemotePass { Stop(__func__); }
- (NSString *)deviceName { Stop(__func__); }
- (nullable id)localizedValueForFieldKey:(nonnull NSString *)key { Stop(__func__); }
@end

@implementation PKPassLibrary
+ (BOOL)isPassLibraryAvailable { Stop(__func__); }
+ (PKSuppressionRequestToken)requestAutomaticPassPresentationSuppressionWithResponseHandler:(nonnull void (^)(PKAutomaticPassPresentationSuppressionResult))responseHandler { Stop(__func__); }
+ (void)endAutomaticPassPresentationSuppressionWithRequestToken:(PKSuppressionRequestToken)requestToken { Stop(__func__); }
+ (BOOL)isSuppressingAutomaticPassPresentation { Stop(__func__); }
+ (BOOL)isPaymentPassActivationAvailable { Stop(__func__); }
- (BOOL)isPaymentPassActivationAvailable { Stop(__func__); }
- (BOOL)isSecureElementPassActivationAvailable { Stop(__func__); }
- (nonnull NSArray<PKPass *> *)passes { Stop(__func__); }
- (nullable PKPass *)passWithPassTypeIdentifier:(nonnull NSString *)identifier serialNumber:(nonnull NSString *)serialNumber { Stop(__func__); }
- (nonnull NSSet<PKSecureElementPass *> *)passesWithReaderIdentifier:(nonnull NSString *)readerIdentifier { Stop(__func__); }
- (nonnull NSArray<PKPass *> *)passesOfType:(PKPassType)passType { Stop(__func__); }
- (nonnull NSArray<PKPaymentPass *> *)remotePaymentPasses { Stop(__func__); }
- (NSArray<PKSecureElementPass *> *)remoteSecureElementPasses { Stop(__func__); }
- (void)removePass:(nonnull PKPass *)pass { Stop(__func__); }
- (BOOL)containsPass:(nonnull PKPass *)pass { Stop(__func__); }
- (BOOL)replacePassWithPass:(nonnull PKPass *)pass { Stop(__func__); }
- (void)addPasses:(nonnull NSArray<PKPass *> *)passes withCompletionHandler:(nullable void (^)(PKPassLibraryAddPassesStatus))completion { Stop(__func__); }
- (void)openPaymentSetup { Stop(__func__); }
- (void)openPaymentSetupWithMerchantIdentifier:(nonnull NSString *)merchantIdentifier { Stop(__func__); }
- (void)presentPaymentPass:(nonnull PKPaymentPass *)pass { Stop(__func__); }
- (void)presentSecureElementPass:(nonnull PKSecureElementPass *)pass { Stop(__func__); }
- (BOOL)canAddPaymentPassWithPrimaryAccountIdentifier:(nonnull NSString *)primaryAccountIdentifier { Stop(__func__); }
- (BOOL)canAddSecureElementPassWithPrimaryAccountIdentifier:(nonnull NSString *)primaryAccountIdentifier { Stop(__func__); }
- (BOOL)canAddFelicaPass { Stop(__func__); }
- (void)activatePaymentPass:(nonnull PKPaymentPass *)paymentPass withActivationData:(nonnull NSData *)activationData completion:(nullable void (^)(BOOL, NSError * _Nonnull))completion { Stop(__func__); }
- (void)activatePaymentPass:(nonnull PKPaymentPass *)paymentPass withActivationCode:(nonnull NSString *)activationCode completion:(nullable void (^)(BOOL, NSError * _Nonnull))completion { Stop(__func__); }
- (void)activateSecureElementPass:(nonnull PKSecureElementPass *)secureElementPass withActivationData:(nonnull NSData *)activationData completion:(nullable void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)signData:(nonnull NSData *)signData withSecureElementPass:(nonnull PKSecureElementPass *)secureElementPass completion:(nonnull void (^)(NSData * _Nullable __strong, NSData * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)encryptedServiceProviderDataForSecureElementPass:(nonnull PKSecureElementPass *)secureElementPass completion:(nonnull void (^)(NSDictionary * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)serviceProviderDataForSecureElementPass:(nonnull PKSecureElementPass *)secureElementPass completion:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (PKPassLibraryAuthorizationStatus)authorizationStatusForCapability:(PKPassLibraryCapability)capability { Stop(__func__); }
- (void)requestAuthorizationForCapability:(PKPassLibraryCapability)capability completion:(nonnull void (^)(PKPassLibraryAuthorizationStatus))completion { Stop(__func__); }
@end

@implementation PKPassRelevantDate
- (NSDateInterval *)interval { Stop(__func__); }
- (NSDate *)date { Stop(__func__); }
@end

@implementation PKPayment
- (PKPaymentToken *)token { Stop(__func__); }
- (PKContact *)billingContact { Stop(__func__); }
- (PKContact *)shippingContact { Stop(__func__); }
- (PKShippingMethod *)shippingMethod { Stop(__func__); }
@end

@implementation PKPaymentAuthorizationController
+ (BOOL)canMakePayments { Stop(__func__); }
+ (BOOL)canMakePaymentsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks { Stop(__func__); }
+ (BOOL)canMakePaymentsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks capabilities:(PKMerchantCapability)capabilties { Stop(__func__); }
- (id<PKPaymentAuthorizationControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<PKPaymentAuthorizationControllerDelegate>)value { Stop(__func__); }
- (nonnull instancetype)initWithPaymentRequest:(nonnull PKPaymentRequest *)request { Stop(__func__); }
- (void)presentWithCompletion:(nullable void (^)(BOOL))completion { Stop(__func__); }
- (void)dismissWithCompletion:(nullable void (^)(void))completion { Stop(__func__); }
+ (BOOL)supportsDisbursements { Stop(__func__); }
+ (BOOL)supportsDisbursementsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks { Stop(__func__); }
+ (BOOL)supportsDisbursementsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks capabilities:(PKMerchantCapability)capabilties { Stop(__func__); }
- (nonnull instancetype)initWithDisbursementRequest:(nonnull PKDisbursementRequest *)request { Stop(__func__); }
@end

@implementation PKPaymentAuthorizationResult
- (nonnull instancetype)initWithStatus:(PKPaymentAuthorizationStatus)status errors:(nullable NSArray<NSError *> *)errors { Stop(__func__); }
- (PKPaymentAuthorizationStatus)status { Stop(__func__); }
- (void)setStatus:(PKPaymentAuthorizationStatus)value { Stop(__func__); }
- (NSArray<NSError *> *)errors { Stop(__func__); }
- (void)setErrors:(NSArray<NSError *> *)value { Stop(__func__); }
- (PKPaymentOrderDetails *)orderDetails { Stop(__func__); }
- (void)setOrderDetails:(PKPaymentOrderDetails *)value { Stop(__func__); }
@end

@implementation PKPaymentAuthorizationViewController
+ (BOOL)canMakePayments { Stop(__func__); }
+ (BOOL)canMakePaymentsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks { Stop(__func__); }
+ (BOOL)canMakePaymentsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks capabilities:(PKMerchantCapability)capabilties { Stop(__func__); }
- (id<PKPaymentAuthorizationViewControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<PKPaymentAuthorizationViewControllerDelegate>)value { Stop(__func__); }
- (nullable instancetype)initWithPaymentRequest:(nonnull PKPaymentRequest *)request { Stop(__func__); }
+ (BOOL)supportsDisbursements { Stop(__func__); }
+ (BOOL)supportsDisbursementsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks { Stop(__func__); }
+ (BOOL)supportsDisbursementsUsingNetworks:(nonnull NSArray<PKPaymentNetwork> *)supportedNetworks capabilities:(PKMerchantCapability)capabilities { Stop(__func__); }
- (nonnull instancetype)initWithDisbursementRequest:(nonnull PKDisbursementRequest *)request { Stop(__func__); }
@end

@implementation PKPaymentButton
+ (nonnull instancetype)buttonWithType:(PKPaymentButtonType)buttonType style:(PKPaymentButtonStyle)buttonStyle { Stop(__func__); }
- (nonnull instancetype)initWithPaymentButtonType:(PKPaymentButtonType)type paymentButtonStyle:(PKPaymentButtonStyle)style { Stop(__func__); }
- (CGFloat)cornerRadius { Stop(__func__); }
- (void)setCornerRadius:(CGFloat)value { Stop(__func__); }
@end

@implementation PKPaymentInformationEventExtension
@end

@implementation PKPaymentMerchantSession
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary *)dictionary { Stop(__func__); }
@end

@implementation PKPaymentMethod
- (NSString *)displayName { Stop(__func__); }
- (PKPaymentNetwork)network { Stop(__func__); }
- (PKPaymentMethodType)type { Stop(__func__); }
- (PKPaymentPass *)paymentPass { Stop(__func__); }
- (PKSecureElementPass *)secureElementPass { Stop(__func__); }
- (CNContact *)billingAddress { Stop(__func__); }
@end

@implementation PKPaymentOrderDetails
- (nonnull instancetype)initWithOrderTypeIdentifier:(nonnull NSString *)orderTypeIdentifier orderIdentifier:(nonnull NSString *)orderIdentifier webServiceURL:(nonnull NSURL *)webServiceURL authenticationToken:(nonnull NSString *)authenticationToken { Stop(__func__); }
- (NSString *)orderTypeIdentifier { Stop(__func__); }
- (void)setOrderTypeIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)orderIdentifier { Stop(__func__); }
- (void)setOrderIdentifier:(NSString *)value { Stop(__func__); }
- (NSURL *)webServiceURL { Stop(__func__); }
- (void)setWebServiceURL:(NSURL *)value { Stop(__func__); }
- (NSString *)authenticationToken { Stop(__func__); }
- (void)setAuthenticationToken:(NSString *)value { Stop(__func__); }
@end

@implementation PKPaymentPass
- (PKPaymentPassActivationState)activationState { Stop(__func__); }
@end

@implementation PKPaymentRequest
+ (nonnull NSArray<PKPaymentNetwork> *)availableNetworks { Stop(__func__); }
+ (nonnull NSError *)paymentContactInvalidErrorWithContactField:(nonnull PKContactField)field localizedDescription:(nullable NSString *)localizedDescription { Stop(__func__); }
+ (nonnull NSError *)paymentShippingAddressInvalidErrorWithKey:(nonnull NSString *)postalAddressKey localizedDescription:(nullable NSString *)localizedDescription { Stop(__func__); }
+ (nonnull NSError *)paymentBillingAddressInvalidErrorWithKey:(nonnull NSString *)postalAddressKey localizedDescription:(nullable NSString *)localizedDescription { Stop(__func__); }
+ (nonnull NSError *)paymentShippingAddressUnserviceableErrorWithLocalizedDescription:(nullable NSString *)localizedDescription { Stop(__func__); }
+ (nonnull NSError *)paymentCouponCodeInvalidErrorWithLocalizedDescription:(nullable NSString *)localizedDescription { Stop(__func__); }
+ (nonnull NSError *)paymentCouponCodeExpiredErrorWithLocalizedDescription:(nullable NSString *)localizedDescription { Stop(__func__); }
- (NSString *)merchantIdentifier { Stop(__func__); }
- (void)setMerchantIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)attributionIdentifier { Stop(__func__); }
- (void)setAttributionIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)countryCode { Stop(__func__); }
- (void)setCountryCode:(NSString *)value { Stop(__func__); }
- (NSArray<PKPaymentNetwork> *)supportedNetworks { Stop(__func__); }
- (void)setSupportedNetworks:(NSArray<PKPaymentNetwork> *)value { Stop(__func__); }
- (NSArray<NSString *> *)unsupportedPrimaryAccountIdentifiers { Stop(__func__); }
- (void)setUnsupportedPrimaryAccountIdentifiers:(NSArray<NSString *> *)value { Stop(__func__); }
- (PKMerchantCapability)merchantCapabilities { Stop(__func__); }
- (void)setMerchantCapabilities:(PKMerchantCapability)value { Stop(__func__); }
- (BOOL)supportsCouponCode { Stop(__func__); }
- (void)setSupportsCouponCode:(BOOL)value { Stop(__func__); }
- (NSString *)couponCode { Stop(__func__); }
- (void)setCouponCode:(NSString *)value { Stop(__func__); }
- (PKMerchantCategoryCode)merchantCategoryCode { Stop(__func__); }
- (void)setMerchantCategoryCode:(PKMerchantCategoryCode)value { Stop(__func__); }
- (NSArray<PKPaymentSummaryItem *> *)paymentSummaryItems { Stop(__func__); }
- (void)setPaymentSummaryItems:(NSArray<PKPaymentSummaryItem *> *)value { Stop(__func__); }
- (NSString *)currencyCode { Stop(__func__); }
- (void)setCurrencyCode:(NSString *)value { Stop(__func__); }
- (NSSet<PKContactField> *)requiredBillingContactFields { Stop(__func__); }
- (void)setRequiredBillingContactFields:(NSSet<PKContactField> *)value { Stop(__func__); }
- (PKAddressField)requiredBillingAddressFields { Stop(__func__); }
- (void)setRequiredBillingAddressFields:(PKAddressField)value { Stop(__func__); }
- (PKContact *)billingContact { Stop(__func__); }
- (void)setBillingContact:(PKContact *)value { Stop(__func__); }
- (NSSet<PKContactField> *)requiredShippingContactFields { Stop(__func__); }
- (void)setRequiredShippingContactFields:(NSSet<PKContactField> *)value { Stop(__func__); }
- (PKAddressField)requiredShippingAddressFields { Stop(__func__); }
- (void)setRequiredShippingAddressFields:(PKAddressField)value { Stop(__func__); }
- (PKContact *)shippingContact { Stop(__func__); }
- (void)setShippingContact:(PKContact *)value { Stop(__func__); }
- (NSArray<PKShippingMethod *> *)shippingMethods { Stop(__func__); }
- (void)setShippingMethods:(NSArray<PKShippingMethod *> *)value { Stop(__func__); }
- (PKShippingType)shippingType { Stop(__func__); }
- (void)setShippingType:(PKShippingType)value { Stop(__func__); }
- (PKShippingContactEditingMode)shippingContactEditingMode { Stop(__func__); }
- (void)setShippingContactEditingMode:(PKShippingContactEditingMode)value { Stop(__func__); }
- (NSData *)applicationData { Stop(__func__); }
- (void)setApplicationData:(NSData *)value { Stop(__func__); }
- (NSSet<NSString *> *)supportedCountries { Stop(__func__); }
- (void)setSupportedCountries:(NSSet<NSString *> *)value { Stop(__func__); }
- (NSArray<PKPaymentTokenContext *> *)multiTokenContexts { Stop(__func__); }
- (void)setMultiTokenContexts:(NSArray<PKPaymentTokenContext *> *)value { Stop(__func__); }
- (PKRecurringPaymentRequest *)recurringPaymentRequest { Stop(__func__); }
- (void)setRecurringPaymentRequest:(PKRecurringPaymentRequest *)value { Stop(__func__); }
- (PKAutomaticReloadPaymentRequest *)automaticReloadPaymentRequest { Stop(__func__); }
- (void)setAutomaticReloadPaymentRequest:(PKAutomaticReloadPaymentRequest *)value { Stop(__func__); }
- (PKDeferredPaymentRequest *)deferredPaymentRequest { Stop(__func__); }
- (void)setDeferredPaymentRequest:(PKDeferredPaymentRequest *)value { Stop(__func__); }
- (PKApplePayLaterAvailability)applePayLaterAvailability { Stop(__func__); }
- (void)setApplePayLaterAvailability:(PKApplePayLaterAvailability)value { Stop(__func__); }
- (BOOL)isDelegatedRequest { Stop(__func__); }
- (void)setIsDelegatedRequest:(BOOL)value { Stop(__func__); }
@end

@implementation PKPaymentRequestCouponCodeUpdate
- (nonnull instancetype)initWithErrors:(nullable NSArray<NSError *> *)errors paymentSummaryItems:(nonnull NSArray<PKPaymentSummaryItem *> *)paymentSummaryItems shippingMethods:(nonnull NSArray<PKShippingMethod *> *)shippingMethods { Stop(__func__); }
- (NSArray<NSError *> *)errors { Stop(__func__); }
- (void)setErrors:(NSArray<NSError *> *)value { Stop(__func__); }
@end

@implementation PKPaymentRequestMerchantSessionUpdate
- (nonnull instancetype)initWithStatus:(PKPaymentAuthorizationStatus)status merchantSession:(nullable PKPaymentMerchantSession *)session { Stop(__func__); }
- (PKPaymentAuthorizationStatus)status { Stop(__func__); }
- (void)setStatus:(PKPaymentAuthorizationStatus)value { Stop(__func__); }
- (PKPaymentMerchantSession *)session { Stop(__func__); }
- (void)setSession:(PKPaymentMerchantSession *)value { Stop(__func__); }
@end

@implementation PKPaymentRequestPaymentMethodUpdate
- (nonnull instancetype)initWithErrors:(nullable NSArray<NSError *> *)errors paymentSummaryItems:(nonnull NSArray<PKPaymentSummaryItem *> *)paymentSummaryItems { Stop(__func__); }
- (NSArray<NSError *> *)errors { Stop(__func__); }
- (void)setErrors:(NSArray<NSError *> *)value { Stop(__func__); }
@end

@implementation PKPaymentRequestShippingContactUpdate
- (nonnull instancetype)initWithErrors:(nullable NSArray<NSError *> *)errors paymentSummaryItems:(nonnull NSArray<PKPaymentSummaryItem *> *)paymentSummaryItems shippingMethods:(nonnull NSArray<PKShippingMethod *> *)shippingMethods { Stop(__func__); }
- (NSArray<PKShippingMethod *> *)shippingMethods { Stop(__func__); }
- (void)setShippingMethods:(NSArray<PKShippingMethod *> *)value { Stop(__func__); }
- (NSArray<NSError *> *)errors { Stop(__func__); }
- (void)setErrors:(NSArray<NSError *> *)value { Stop(__func__); }
@end

@implementation PKPaymentRequestShippingMethodUpdate
@end

@implementation PKPaymentRequestUpdate
- (nonnull instancetype)initWithPaymentSummaryItems:(nonnull NSArray<PKPaymentSummaryItem *> *)paymentSummaryItems { Stop(__func__); }
- (PKPaymentAuthorizationStatus)status { Stop(__func__); }
- (void)setStatus:(PKPaymentAuthorizationStatus)value { Stop(__func__); }
- (NSArray<PKPaymentSummaryItem *> *)paymentSummaryItems { Stop(__func__); }
- (void)setPaymentSummaryItems:(NSArray<PKPaymentSummaryItem *> *)value { Stop(__func__); }
- (NSArray<PKShippingMethod *> *)shippingMethods { Stop(__func__); }
- (void)setShippingMethods:(NSArray<PKShippingMethod *> *)value { Stop(__func__); }
- (NSArray<PKPaymentTokenContext *> *)multiTokenContexts { Stop(__func__); }
- (void)setMultiTokenContexts:(NSArray<PKPaymentTokenContext *> *)value { Stop(__func__); }
- (PKRecurringPaymentRequest *)recurringPaymentRequest { Stop(__func__); }
- (void)setRecurringPaymentRequest:(PKRecurringPaymentRequest *)value { Stop(__func__); }
- (PKAutomaticReloadPaymentRequest *)automaticReloadPaymentRequest { Stop(__func__); }
- (void)setAutomaticReloadPaymentRequest:(PKAutomaticReloadPaymentRequest *)value { Stop(__func__); }
- (PKDeferredPaymentRequest *)deferredPaymentRequest { Stop(__func__); }
- (void)setDeferredPaymentRequest:(PKDeferredPaymentRequest *)value { Stop(__func__); }
@end

@implementation PKPaymentSummaryItem
+ (nonnull instancetype)summaryItemWithLabel:(nonnull NSString *)label amount:(nonnull NSDecimalNumber *)amount { Stop(__func__); }
+ (nonnull instancetype)summaryItemWithLabel:(nonnull NSString *)label amount:(nonnull NSDecimalNumber *)amount type:(PKPaymentSummaryItemType)type { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (NSDecimalNumber *)amount { Stop(__func__); }
- (void)setAmount:(NSDecimalNumber *)value { Stop(__func__); }
- (PKPaymentSummaryItemType)type { Stop(__func__); }
- (void)setType:(PKPaymentSummaryItemType)value { Stop(__func__); }
@end

@implementation PKPaymentToken
- (PKPaymentMethod *)paymentMethod { Stop(__func__); }
- (NSString *)paymentInstrumentName { Stop(__func__); }
- (NSString *)paymentNetwork { Stop(__func__); }
- (NSString *)transactionIdentifier { Stop(__func__); }
- (NSData *)paymentData { Stop(__func__); }
@end

@implementation PKPaymentTokenContext
- (NSString *)merchantIdentifier { Stop(__func__); }
- (void)setMerchantIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)externalIdentifier { Stop(__func__); }
- (void)setExternalIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)merchantName { Stop(__func__); }
- (void)setMerchantName:(NSString *)value { Stop(__func__); }
- (NSString *)merchantDomain { Stop(__func__); }
- (void)setMerchantDomain:(NSString *)value { Stop(__func__); }
- (NSDecimalNumber *)amount { Stop(__func__); }
- (void)setAmount:(NSDecimalNumber *)value { Stop(__func__); }
- (nonnull instancetype)initWithMerchantIdentifier:(nonnull NSString *)merchantIdentifier externalIdentifier:(nonnull NSString *)externalIdentifier merchantName:(nonnull NSString *)merchantName merchantDomain:(nullable NSString *)merchantDomain amount:(nonnull NSDecimalNumber *)amount { Stop(__func__); }
@end

@implementation PKRecurringPaymentRequest
- (NSString *)paymentDescription { Stop(__func__); }
- (void)setPaymentDescription:(NSString *)value { Stop(__func__); }
- (PKRecurringPaymentSummaryItem *)regularBilling { Stop(__func__); }
- (void)setRegularBilling:(PKRecurringPaymentSummaryItem *)value { Stop(__func__); }
- (PKRecurringPaymentSummaryItem *)trialBilling { Stop(__func__); }
- (void)setTrialBilling:(PKRecurringPaymentSummaryItem *)value { Stop(__func__); }
- (NSString *)billingAgreement { Stop(__func__); }
- (void)setBillingAgreement:(NSString *)value { Stop(__func__); }
- (NSURL *)managementURL { Stop(__func__); }
- (void)setManagementURL:(NSURL *)value { Stop(__func__); }
- (NSURL *)tokenNotificationURL { Stop(__func__); }
- (void)setTokenNotificationURL:(NSURL *)value { Stop(__func__); }
- (nonnull instancetype)initWithPaymentDescription:(nonnull NSString *)paymentDescription regularBilling:(nonnull PKRecurringPaymentSummaryItem *)regularBilling managementURL:(nonnull NSURL *)managementURL { Stop(__func__); }
@end

@implementation PKRecurringPaymentSummaryItem
- (NSDate *)startDate { Stop(__func__); }
- (void)setStartDate:(NSDate *)value { Stop(__func__); }
- (NSCalendarUnit)intervalUnit { Stop(__func__); }
- (void)setIntervalUnit:(NSCalendarUnit)value { Stop(__func__); }
- (NSInteger)intervalCount { Stop(__func__); }
- (void)setIntervalCount:(NSInteger)value { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (void)setEndDate:(NSDate *)value { Stop(__func__); }
@end

@implementation PKSecureElementPass
- (NSString *)primaryAccountIdentifier { Stop(__func__); }
- (NSString *)primaryAccountNumberSuffix { Stop(__func__); }
- (NSString *)deviceAccountIdentifier { Stop(__func__); }
- (NSString *)deviceAccountNumberSuffix { Stop(__func__); }
- (PKSecureElementPassActivationState)passActivationState { Stop(__func__); }
- (BOOL)isProvisioningAvailable { Stop(__func__); }
- (NSString *)devicePassIdentifier { Stop(__func__); }
- (NSString *)pairedTerminalIdentifier { Stop(__func__); }
@end

@implementation PKShareablePassMetadata
- (nullable instancetype)initWithProvisioningCredentialIdentifier:(nonnull NSString *)credentialIdentifier cardConfigurationIdentifier:(nonnull NSString *)cardConfigurationIdentifier sharingInstanceIdentifier:(nonnull NSString *)sharingInstanceIdentifier passThumbnailImage:(nonnull CGImageRef)passThumbnailImage ownerDisplayName:(nonnull NSString *)ownerDisplayName localizedDescription:(nonnull NSString *)localizedDescription { Stop(__func__); }
- (nonnull instancetype)initWithProvisioningCredentialIdentifier:(nonnull NSString *)credentialIdentifier sharingInstanceIdentifier:(nonnull NSString *)sharingInstanceIdentifier passThumbnailImage:(nonnull CGImageRef)passThumbnailImage ownerDisplayName:(nonnull NSString *)ownerDisplayName localizedDescription:(nonnull NSString *)localizedDescription accountHash:(nonnull NSString *)accountHash templateIdentifier:(nonnull NSString *)templateIdentifier relyingPartyIdentifier:(nonnull NSString *)relyingPartyIdentifier requiresUnifiedAccessCapableDevice:(BOOL)requiresUnifiedAccessCapableDevice { Stop(__func__); }
- (nonnull instancetype)initWithProvisioningCredentialIdentifier:(nonnull NSString *)credentialIdentifier sharingInstanceIdentifier:(nonnull NSString *)sharingInstanceIdentifier cardTemplateIdentifier:(nonnull NSString *)templateIdentifier preview:(nonnull PKShareablePassMetadataPreview *)preview { Stop(__func__); }
- (nonnull instancetype)initWithProvisioningCredentialIdentifier:(nonnull NSString *)credentialIdentifier sharingInstanceIdentifier:(nonnull NSString *)sharingInstanceIdentifier cardConfigurationIdentifier:(nonnull NSString *)templateIdentifier preview:(nonnull PKShareablePassMetadataPreview *)preview { Stop(__func__); }
- (NSString *)credentialIdentifier { Stop(__func__); }
- (NSString *)sharingInstanceIdentifier { Stop(__func__); }
- (NSString *)templateIdentifier { Stop(__func__); }
- (NSString *)cardTemplateIdentifier { Stop(__func__); }
- (NSString *)cardConfigurationIdentifier { Stop(__func__); }
- (BOOL)requiresUnifiedAccessCapableDevice { Stop(__func__); }
- (void)setRequiresUnifiedAccessCapableDevice:(BOOL)value { Stop(__func__); }
- (NSString *)serverEnvironmentIdentifier { Stop(__func__); }
- (void)setServerEnvironmentIdentifier:(NSString *)value { Stop(__func__); }
- (PKShareablePassMetadataPreview *)preview { Stop(__func__); }
- (CGImageRef)passThumbnailImage { Stop(__func__); }
- (NSString *)localizedDescription { Stop(__func__); }
- (NSString *)ownerDisplayName { Stop(__func__); }
- (NSString *)accountHash { Stop(__func__); }
- (void)setAccountHash:(NSString *)value { Stop(__func__); }
- (NSString *)relyingPartyIdentifier { Stop(__func__); }
- (void)setRelyingPartyIdentifier:(NSString *)value { Stop(__func__); }
@end

@implementation PKShareablePassMetadataPreview
- (nonnull instancetype)initWithTemplateIdentifier:(nonnull NSString *)templateIdentifier { Stop(__func__); }
+ (nonnull instancetype)previewWithTemplateIdentifier:(nonnull NSString *)templateIdentifier { Stop(__func__); }
- (NSString *)ownerDisplayName { Stop(__func__); }
- (void)setOwnerDisplayName:(NSString *)value { Stop(__func__); }
- (NSString *)provisioningTemplateIdentifier { Stop(__func__); }
@end

@implementation PKShippingMethod
- (NSString *)identifier { Stop(__func__); }
- (void)setIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)detail { Stop(__func__); }
- (void)setDetail:(NSString *)value { Stop(__func__); }
- (PKDateComponentsRange *)dateComponentsRange { Stop(__func__); }
- (void)setDateComponentsRange:(PKDateComponentsRange *)value { Stop(__func__); }
@end

@implementation PKStoredValuePassBalance
- (NSDecimalNumber *)amount { Stop(__func__); }
- (NSString *)currencyCode { Stop(__func__); }
- (PKStoredValuePassBalanceType)balanceType { Stop(__func__); }
- (NSDate *)expiryDate { Stop(__func__); }
- (BOOL)isEqualToBalance:(nonnull PKStoredValuePassBalance *)balance { Stop(__func__); }
@end

@implementation PKStoredValuePassProperties
+ (nullable instancetype)passPropertiesForPass:(nonnull PKPass *)pass { Stop(__func__); }
- (BOOL)isBlacklisted { Stop(__func__); }
- (BOOL)isBlocked { Stop(__func__); }
- (NSDate *)expirationDate { Stop(__func__); }
- (NSArray<PKStoredValuePassBalance *> *)balances { Stop(__func__); }
@end

@implementation PKSuicaPassProperties
+ (nullable instancetype)passPropertiesForPass:(nonnull PKPass *)pass { Stop(__func__); }
- (NSDecimalNumber *)transitBalance { Stop(__func__); }
- (NSString *)transitBalanceCurrencyCode { Stop(__func__); }
- (BOOL)isInStation { Stop(__func__); }
- (BOOL)isInShinkansenStation { Stop(__func__); }
- (BOOL)isBalanceAllowedForCommute { Stop(__func__); }
- (BOOL)isLowBalanceGateNotificationEnabled { Stop(__func__); }
- (BOOL)isGreenCarTicketUsed { Stop(__func__); }
- (BOOL)isBlacklisted { Stop(__func__); }
@end

@implementation PKTransitPassProperties
- (NSDecimalNumber *)transitBalance { Stop(__func__); }
- (NSString *)transitBalanceCurrencyCode { Stop(__func__); }
- (BOOL)isBlacklisted { Stop(__func__); }
- (NSDate *)expirationDate { Stop(__func__); }
- (BOOL)isBlocked { Stop(__func__); }
- (BOOL)isInStation { Stop(__func__); }
@end

@implementation PKVehicleConnectionSession
- (id<PKVehicleConnectionDelegate>)delegate { Stop(__func__); }
- (PKVehicleConnectionSessionConnectionState)connectionStatus { Stop(__func__); }
+ (void)sessionForPass:(nonnull PKSecureElementPass *)pass delegate:(nonnull id<PKVehicleConnectionDelegate>)delegate completion:(nonnull void (^)(PKVehicleConnectionSession * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (BOOL)sendData:(nonnull NSData *)message error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)invalidate { Stop(__func__); }
@end
