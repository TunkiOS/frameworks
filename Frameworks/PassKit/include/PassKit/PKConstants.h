#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef NSString *PKEncryptionScheme __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

extern const PKEncryptionScheme PKEncryptionSchemeECC_V2 API_AVAILABLE(ios(9.0));
extern const PKEncryptionScheme PKEncryptionSchemeRSA_V2 API_AVAILABLE(ios(10.0));
typedef NSString *PKPaymentNetwork __attribute__((swift_wrapper(struct)));
extern const PKPaymentNetwork PKPaymentNetworkAmex API_AVAILABLE(macos(11.0), ios(8.0), watchos(3.0));
extern const PKPaymentNetwork PKPaymentNetworkBancomat API_DEPRECATED("No longer supported.", macos(12.0, 14.0), ios(16.0, 17.0), watchos(9.0, 10.0));
extern const PKPaymentNetwork PKPaymentNetworkPagoBancomat API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0));
extern const PKPaymentNetwork PKPaymentNetworkBancontact API_AVAILABLE(macos(12.0), ios(16.0), watchos(9.0));
extern const PKPaymentNetwork PKPaymentNetworkCarteBancaire API_DEPRECATED("No longer supported.", macos(10.13, 11.0), ios(10.3, 11.0), watchos(3.2, 4.0));
extern const PKPaymentNetwork PKPaymentNetworkCarteBancaires API_DEPRECATED("No longer supported.", macos(10.13, 11.0), ios(11.0, 11.2), watchos(4.0, 4.2));
extern const PKPaymentNetwork PKPaymentNetworkCartesBancaires API_AVAILABLE(macos(11.0), ios(11.2), watchos(4.2));
extern const PKPaymentNetwork PKPaymentNetworkChinaUnionPay API_AVAILABLE(macos(11.0), ios(9.2), watchos(3.0));
extern const PKPaymentNetwork PKPaymentNetworkDankort API_AVAILABLE(macos(12.1), ios(15.1), watchos(8.1));
extern const PKPaymentNetwork PKPaymentNetworkDiscover API_AVAILABLE(macos(11.0), ios(9.0), watchos(3.0));
extern const PKPaymentNetwork PKPaymentNetworkEftpos API_AVAILABLE(macos(11.0), ios(12.0), watchos(5.0));
extern const PKPaymentNetwork PKPaymentNetworkElectron API_AVAILABLE(macos(11.0), ios(12.0), watchos(5.0));
extern const PKPaymentNetwork PKPaymentNetworkElo API_AVAILABLE(macos(11.0), ios(12.1.1), watchos(5.1.2));
extern const PKPaymentNetwork PKPaymentNetworkIDCredit API_AVAILABLE(macos(11.0), ios(10.3), watchos(3.2));
extern const PKPaymentNetwork PKPaymentNetworkInterac API_AVAILABLE(macos(11.0), ios(9.2), watchos(3.0));
extern const PKPaymentNetwork PKPaymentNetworkJCB API_AVAILABLE(macos(11.0), ios(10.1), watchos(3.1));
extern const PKPaymentNetwork PKPaymentNetworkMada API_AVAILABLE(macos(11.0), ios(12.1.1), watchos(5.1.2));
extern const PKPaymentNetwork PKPaymentNetworkMaestro API_AVAILABLE(macos(11.0), ios(12.0), watchos(5.0));
extern const PKPaymentNetwork PKPaymentNetworkMasterCard API_AVAILABLE(macos(11.0), ios(8.0), watchos(3.0));
extern const PKPaymentNetwork PKPaymentNetworkMir API_AVAILABLE(macos(11.5), ios(14.5), watchos(7.5));
extern const PKPaymentNetwork PKPaymentNetworkPrivateLabel API_AVAILABLE(macos(11.0), ios(9.0), watchos(3.0));
extern const PKPaymentNetwork PKPaymentNetworkQuicPay API_AVAILABLE(macos(11.0), ios(10.3), watchos(3.2));
extern const PKPaymentNetwork PKPaymentNetworkSuica API_AVAILABLE(macos(11.0), ios(10.1), watchos(3.1));
extern const PKPaymentNetwork PKPaymentNetworkVisa API_AVAILABLE(macos(11.0), ios(8.0), watchos(3.0));
extern const PKPaymentNetwork PKPaymentNetworkVPay API_AVAILABLE(macos(11.0), ios(12.0), watchos(5.0));
extern const PKPaymentNetwork PKPaymentNetworkBarcode API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0));
extern const PKPaymentNetwork PKPaymentNetworkGirocard API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0));
extern const PKPaymentNetwork PKPaymentNetworkWaon API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0));
extern const PKPaymentNetwork PKPaymentNetworkNanaco API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0));
extern const PKPaymentNetwork PKPaymentNetworkPostFinance API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4));
extern const PKPaymentNetwork PKPaymentNetworkTmoney API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0));
extern const PKPaymentNetwork PKPaymentNetworkMeeza API_AVAILABLE(macos(14.4), ios(17.4), watchos(10.4));
extern const PKPaymentNetwork PKPaymentNetworkNAPAS API_AVAILABLE(macos(14.5), ios(17.5), watchos(10.5));
extern const PKPaymentNetwork PKPaymentNetworkBankAxept API_AVAILABLE(macos(14.5), ios(17.5), watchos(10.5));
extern const PKPaymentNetwork PKPaymentNetworkHimyan API_AVAILABLE(macos(15.4), ios(18.4), watchos(11.4));
extern const PKPaymentNetwork PKPaymentNetworkJaywan API_AVAILABLE(macos(15.4), ios(18.4), watchos(11.4));
extern const PKPaymentNetwork PKPaymentNetworkMyDebit API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0));
extern const PKPaymentNetwork PKPaymentNetworkConecs API_AVAILABLE(macos(26.2), ios(26.2), watchos(26.2));
extern const PKPaymentNetwork PKPaymentNetworkElCorteIngles API_AVAILABLE(macos(26.4), ios(26.4), watchos(26.4));
extern const PKPaymentNetwork PKPaymentNetworkRuPay API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0));
extern const PKPaymentNetwork PKPaymentNetworkVerve API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0));
extern const PKPaymentNetwork PKPaymentNetworkHumo API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0));
extern const PKPaymentNetwork PKPaymentNetworkUzCard API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0));
extern const PKPaymentNetwork PKPaymentNetworkPayPak API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0));
extern const PKPaymentNetwork PKPaymentNetworkMaal API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0));
extern const PKPaymentNetwork PKPaymentNetworkElcard API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0));
typedef NSString *PKContactField __attribute__((swift_wrapper(enum)));
extern const PKContactField PKContactFieldPostalAddress API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0));
extern const PKContactField PKContactFieldEmailAddress API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0));
extern const PKContactField PKContactFieldPhoneNumber API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0));
extern const PKContactField PKContactFieldName API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0));
extern const PKContactField PKContactFieldPhoneticName API_AVAILABLE(macos(11.0), ios(11.0), watchos(4.0));
enum __attribute__((enum_extensibility(open))) PKPaymentAuthorizationStatus : NSInteger;
typedef enum PKPaymentAuthorizationStatus PKPaymentAuthorizationStatus;

enum API_AVAILABLE(macos(11.0), ios(8.0), watchos(3.0)) PKPaymentAuthorizationStatus : NSInteger {
    PKPaymentAuthorizationStatusSuccess,
    PKPaymentAuthorizationStatusFailure,
    PKPaymentAuthorizationStatusInvalidBillingPostalAddress API_DEPRECATED("No longer supported.", ios(8.0, 11.0), watchos(3.0, 4.0)),
    PKPaymentAuthorizationStatusInvalidShippingPostalAddress API_DEPRECATED("No longer supported.", ios(8.0, 11.0), watchos(3.0, 4.0)),
    PKPaymentAuthorizationStatusInvalidShippingContact API_DEPRECATED("No longer supported.", ios(8.0, 11.0), watchos(3.0, 4.0)),
    PKPaymentAuthorizationStatusPINRequired API_AVAILABLE(macos(11.0), ios(9.2), watchos(3.0)),
    PKPaymentAuthorizationStatusPINIncorrect API_AVAILABLE(macos(11.0), ios(9.2), watchos(3.0)),
    PKPaymentAuthorizationStatusPINLockout API_AVAILABLE(macos(11.0), ios(9.2), watchos(3.0))
};
enum __attribute__((enum_extensibility(open))) PKPaymentButtonStyle : NSInteger;
typedef enum PKPaymentButtonStyle PKPaymentButtonStyle;

enum API_AVAILABLE(macos(11.0), ios(8.3), watchos(3.0)) PKPaymentButtonStyle : NSInteger {
    PKPaymentButtonStyleWhite = 0,
    PKPaymentButtonStyleWhiteOutline,
    PKPaymentButtonStyleBlack,
    PKPaymentButtonStyleAutomatic API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0))
};
enum __attribute__((enum_extensibility(open))) PKPaymentButtonType : NSInteger;
typedef enum PKPaymentButtonType PKPaymentButtonType;

enum API_AVAILABLE(macos(11.0), ios(8.3), watchos(3.0)) PKPaymentButtonType : NSInteger {
    PKPaymentButtonTypePlain = 0,
    PKPaymentButtonTypeBuy,
    PKPaymentButtonTypeSetUp API_AVAILABLE(macos(11.0), ios(9.0), watchos(3.0)),
    PKPaymentButtonTypeInStore API_AVAILABLE(macos(11.0), ios(10.0), watchos(3.0)),
    PKPaymentButtonTypeDonate API_AVAILABLE(macos(11.0), ios(10.2), watchos(3.2)),
    PKPaymentButtonTypeCheckout API_AVAILABLE(macos(11.0), ios(12.0), watchos(5.0)),
    PKPaymentButtonTypeBook API_AVAILABLE(macos(11.0), ios(12.0), watchos(5.0)),
    PKPaymentButtonTypeSubscribe API_AVAILABLE(macos(11.0), ios(12.0), watchos(5.0)),
    PKPaymentButtonTypeReload API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0)),
    PKPaymentButtonTypeAddMoney API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0)),
    PKPaymentButtonTypeTopUp API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0)),
    PKPaymentButtonTypeOrder API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0)),
    PKPaymentButtonTypeRent API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0)),
    PKPaymentButtonTypeSupport API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0)),
    PKPaymentButtonTypeContribute API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0)),
    PKPaymentButtonTypeTip API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0)),
    PKPaymentButtonTypeContinue API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0))
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) PKRadioTechnology : NSUInteger;
typedef enum PKRadioTechnology PKRadioTechnology;

enum API_AVAILABLE(ios(14.5), watchos(7.3)) PKRadioTechnology : NSUInteger {
    PKRadioTechnologyNone = 0,
    PKRadioTechnologyNFC = 1 << 0,
    PKRadioTechnologyBluetooth = 1 << 1
};

#ifdef __cplusplus
}
#endif
