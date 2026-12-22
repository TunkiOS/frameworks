#pragma once
#include <os/availability.h>
#import <PassKit/PKConstants.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const _Nonnull PKPassKitErrorDomain API_AVAILABLE(macos(10.12), ios(6.0), watchos(3.0));
enum PKPassKitErrorCode : NSInteger;
typedef enum PKPassKitErrorCode PKPassKitErrorCode;

enum __attribute__((ns_error_domain(PKPassKitErrorDomain))) API_AVAILABLE(macos(10.12), ios(6.0), watchos(3.0)) PKPassKitErrorCode : NSInteger {
    PKUnknownError = -1,
    PKInvalidDataError = 1,
    PKUnsupportedVersionError,
    PKInvalidSignature,
    PKNotEntitledError
};
extern NSString *const _Nonnull PKPaymentErrorDomain API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0));
enum PKPaymentErrorCode : NSInteger;
typedef enum PKPaymentErrorCode PKPaymentErrorCode;

enum __attribute__((ns_error_domain(PKPaymentErrorDomain))) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0)) PKPaymentErrorCode : NSInteger {
    PKPaymentUnknownError = -1,
    PKPaymentShippingContactInvalidError = 1,
    PKPaymentBillingContactInvalidError,
    PKPaymentShippingAddressUnserviceableError,
    PKPaymentCouponCodeInvalidError API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos),
    PKPaymentCouponCodeExpiredError API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos)
};
typedef NSString *PKPaymentErrorKey __attribute__((swift_wrapper(enum)));
extern const PKPaymentErrorKey _Nonnull PKPaymentErrorContactFieldUserInfoKey API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0));
extern const PKPaymentErrorKey _Nonnull PKPaymentErrorPostalAddressUserInfoKey API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0));
extern NSString *const _Nonnull PKDisbursementErrorDomain API_AVAILABLE(macos(15.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos);
enum PKDisbursementErrorCode : NSInteger;
typedef enum PKDisbursementErrorCode PKDisbursementErrorCode;

enum __attribute__((ns_error_domain(PKDisbursementErrorDomain))) API_AVAILABLE(macos(15.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos) PKDisbursementErrorCode : NSInteger {
    PKDisbursementUnknownError = -1,
    PKDisbursementUnsupportedCardError = 1,
    PKDisbursementRecipientContactInvalidError
};
typedef NSString *PKDisbursementErrorKey __attribute__((swift_wrapper(enum)));
extern const PKDisbursementErrorKey _Nonnull PKDisbursementErrorContactFieldUserInfoKey API_AVAILABLE(macos(15.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos);
enum __attribute__((enum_extensibility(open))) PKAddPaymentPassError : NSInteger;
typedef enum PKAddPaymentPassError PKAddPaymentPassError;

enum API_AVAILABLE(macos(10.15), ios(9.0), watchos(6.0)) PKAddPaymentPassError : NSInteger {
    PKAddPaymentPassErrorUnsupported,
    PKAddPaymentPassErrorUserCancelled,
    PKAddPaymentPassErrorSystemCancelled
};
extern NSString *const PKAddSecureElementPassErrorDomain API_AVAILABLE(ios(13.4));
enum PKAddSecureElementPassErrorCode : NSInteger;
typedef enum PKAddSecureElementPassErrorCode PKAddSecureElementPassErrorCode;

enum __attribute__((ns_error_domain(PKAddSecureElementPassErrorDomain))) API_AVAILABLE(ios(13.4)) PKAddSecureElementPassErrorCode : NSInteger {
    PKAddSecureElementPassGenericError API_AVAILABLE(ios(18.0)) = 0,
    PKAddSecureElementPassUnknownError API_DEPRECATED("No longer supported.", ios(13.4, 18.0)) = PKAddSecureElementPassGenericError,
    PKAddSecureElementPassUserCanceledError,
    PKAddSecureElementPassUnavailableError,
    PKAddSecureElementPassInvalidConfigurationError,
    PKAddSecureElementPassDeviceNotSupportedError,
    PKAddSecureElementPassDeviceNotReadyError,
    PKAddSecureElementPassOSVersionNotSupportedError
};
extern NSString *const PKShareSecureElementPassErrorDomain API_AVAILABLE(ios(16.0));
enum PKShareSecureElementPassErrorCode : NSInteger;
typedef enum PKShareSecureElementPassErrorCode PKShareSecureElementPassErrorCode;

enum __attribute__((ns_error_domain(PKShareSecureElementPassErrorDomain))) API_AVAILABLE(ios(16.0)) PKShareSecureElementPassErrorCode : NSInteger {
    PKShareSecureElementPassUnknownError,
    PKShareSecureElementPassSetupError
};

#ifdef __cplusplus
}
#endif
