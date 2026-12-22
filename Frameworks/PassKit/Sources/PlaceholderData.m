// The constants PassKit exports, with the values the installed library holds.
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

NSString *const PKAddSecureElementPassErrorDomain = @"PKAddSecureElementPassErrorDomain";
const PKContactField PKContactFieldEmailAddress = @"email";
const PKContactField PKContactFieldName = @"name";
const PKContactField PKContactFieldPhoneNumber = @"phone";
const PKContactField PKContactFieldPhoneticName = @"phoneticName";
const PKContactField PKContactFieldPostalAddress = @"post";
const PKDisbursementErrorKey _Nonnull PKDisbursementErrorContactFieldUserInfoKey = @"PKDisbursementErrorContactField";
NSString *const _Nonnull PKDisbursementErrorDomain = @"PKDisbursementErrorDomain";
const PKEncryptionScheme PKEncryptionSchemeECC_V2 = @"EV_ECC_v2";
const PKEncryptionScheme PKEncryptionSchemeRSA_V2 = @"EV_RSA_v2";
const PKMerchantCategoryCode PKMerchantCategoryCodeNone = 0;
NSString *const _Nonnull PKPassKitErrorDomain = @"PKPassKitErrorDomain";
const PKPassLibraryNotificationKey _Nonnull PKPassLibraryAddedPassesUserInfoKey = @"PKPassLibraryAddedPassesUserInfo";
const PKPassLibraryNotificationName _Nonnull PKPassLibraryDidChangeNotification = @"PKPassLibraryDidChangeNotification";
const PKPassLibraryNotificationKey _Nonnull PKPassLibraryPassTypeIdentifierUserInfoKey = @"PKPassLibraryPassTypeIdentifierUserInfo";
const PKPassLibraryNotificationKey _Nonnull PKPassLibraryRecoveredPassesUserInfoKey = @"PKPassLibraryRecoveredPassesUserInfoKey";
const PKPassLibraryNotificationName _Nonnull PKPassLibraryRemotePaymentPassesDidChangeNotification = @"PKPassLibraryRemotePaymentPassesDidChange";
const PKPassLibraryNotificationKey _Nonnull PKPassLibraryRemovedPassInfosUserInfoKey = @"PKPassLibraryRemovedPassInfosUserInfo";
const PKPassLibraryNotificationKey _Nonnull PKPassLibraryReplacementPassesUserInfoKey = @"PKPassLibraryReplacementPassesUserInfo";
const PKPassLibraryNotificationKey _Nonnull PKPassLibrarySerialNumberUserInfoKey = @"PKPassLibrarySerialNumberUserInfo";
const PKPaymentErrorKey _Nonnull PKPaymentErrorContactFieldUserInfoKey = @"PKPaymentErrorContactField";
NSString *const _Nonnull PKPaymentErrorDomain = @"PKPaymentErrorDomain";
const PKPaymentErrorKey _Nonnull PKPaymentErrorPostalAddressUserInfoKey = @"PKPaymentErrorPostalAddress";
const PKPaymentNetwork PKPaymentNetworkAmex = @"AmEx";
const PKPaymentNetwork PKPaymentNetworkBancomat = @"Bancomat";
const PKPaymentNetwork PKPaymentNetworkBancontact = @"Bancontact";
const PKPaymentNetwork PKPaymentNetworkBankAxept = @"BankAxept";
const PKPaymentNetwork PKPaymentNetworkBarcode = @"Barcode";
const PKPaymentNetwork PKPaymentNetworkCarteBancaire = @"CarteBancaire";
const PKPaymentNetwork PKPaymentNetworkCarteBancaires = @"CarteBancaires";
const PKPaymentNetwork PKPaymentNetworkCartesBancaires = @"CartesBancaires";
const PKPaymentNetwork PKPaymentNetworkChinaUnionPay = @"ChinaUnionPay";
const PKPaymentNetwork PKPaymentNetworkConecs = @"Conecs";
const PKPaymentNetwork PKPaymentNetworkDankort = @"Dankort";
const PKPaymentNetwork PKPaymentNetworkDiscover = @"Discover";
const PKPaymentNetwork PKPaymentNetworkEftpos = @"Eftpos";
const PKPaymentNetwork PKPaymentNetworkElCorteIngles = @"ElCorteIngles";
const PKPaymentNetwork PKPaymentNetworkElcard = @"Elcard";
const PKPaymentNetwork PKPaymentNetworkElectron = @"Electron";
const PKPaymentNetwork PKPaymentNetworkElo = @"Elo";
const PKPaymentNetwork PKPaymentNetworkGirocard = @"girocard";
const PKPaymentNetwork PKPaymentNetworkHimyan = @"Himyan";
const PKPaymentNetwork PKPaymentNetworkHumo = @"Humo";
const PKPaymentNetwork PKPaymentNetworkIDCredit = @"iD";
const PKPaymentNetwork PKPaymentNetworkInterac = @"Interac";
const PKPaymentNetwork PKPaymentNetworkJCB = @"JCB";
const PKPaymentNetwork PKPaymentNetworkJaywan = @"Jaywan";
const PKPaymentNetwork PKPaymentNetworkMaal = @"Maal";
const PKPaymentNetwork PKPaymentNetworkMada = @"mada";
const PKPaymentNetwork PKPaymentNetworkMaestro = @"Maestro";
const PKPaymentNetwork PKPaymentNetworkMasterCard = @"MasterCard";
const PKPaymentNetwork PKPaymentNetworkMeeza = @"Meeza";
const PKPaymentNetwork PKPaymentNetworkMir = @"Mir";
const PKPaymentNetwork PKPaymentNetworkMyDebit = @"MyDebit";
const PKPaymentNetwork PKPaymentNetworkNAPAS = @"NAPAS";
const PKPaymentNetwork PKPaymentNetworkNanaco = @"nanaco";
const PKPaymentNetwork PKPaymentNetworkPagoBancomat = @"PagoBancomat";
const PKPaymentNetwork PKPaymentNetworkPayPak = @"PayPak";
const PKPaymentNetwork PKPaymentNetworkPostFinance = @"PostFinanceAG";
const PKPaymentNetwork PKPaymentNetworkPrivateLabel = @"PrivateLabel";
const PKPaymentNetwork PKPaymentNetworkQuicPay = @"QUICPay";
const PKPaymentNetwork PKPaymentNetworkRuPay = @"RuPay";
const PKPaymentNetwork PKPaymentNetworkSuica = @"Suica";
const PKPaymentNetwork PKPaymentNetworkTmoney = @"TMONEY";
const PKPaymentNetwork PKPaymentNetworkUzCard = @"UzCard";
const PKPaymentNetwork PKPaymentNetworkVPay = @"VPay";
const PKPaymentNetwork PKPaymentNetworkVerve = @"Verve";
const PKPaymentNetwork PKPaymentNetworkVisa = @"Visa";
const PKPaymentNetwork PKPaymentNetworkWaon = @"WAON";
NSString *const PKShareSecureElementPassErrorDomain = @"PKShareSecureElementPassErrorDomain";
const PKStoredValuePassBalanceType _Nonnull PKStoredValuePassBalanceTypeCash = @"com.apple.wallet.storedvaluepassbalancetype.cash";
const PKStoredValuePassBalanceType _Nonnull PKStoredValuePassBalanceTypeLoyaltyPoints = @"com.apple.wallet.storedvaluepassbalancetype.loyaltypoints";
