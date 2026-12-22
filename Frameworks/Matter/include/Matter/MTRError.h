#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const NSErrorDomain _Nonnull MTRErrorDomain __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern const NSErrorDomain _Nonnull MTRInteractionErrorDomain __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
enum MTRErrorCode : NSInteger;
typedef enum MTRErrorCode MTRErrorCode;

enum __attribute__((ns_error_domain(MTRErrorDomain))) __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1)) MTRErrorCode : NSInteger {
    MTRErrorCodeGeneralError = 1,
    MTRErrorCodeInvalidStringLength = 2,
    MTRErrorCodeInvalidIntegerValue = 3,
    MTRErrorCodeInvalidArgument = 4,
    MTRErrorCodeInvalidMessageLength = 5,
    MTRErrorCodeInvalidState = 6,
    MTRErrorCodeWrongAddressType = 7,
    MTRErrorCodeIntegrityCheckFailed = 8,
    MTRErrorCodeTimeout = 9,
    MTRErrorCodeBufferTooSmall = 10,
    MTRErrorCodeFabricExists = 11,
    MTRErrorCodeUnknownSchema __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0)) = 12,
    MTRErrorCodeSchemaMismatch __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0)) = 13,
    MTRErrorCodeTLVDecodeFailed __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0)) = 14,
    MTRErrorCodeDNSSDUnauthorized __attribute__((visibility("default"))) API_AVAILABLE(ios(17.2), macos(14.2), watchos(10.2), tvos(17.2)) = 15,
    MTRErrorCodeCancelled __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6)) = 16,
    MTRErrorCodeAccessDenied __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4)) = 17,
    MTRErrorCodeBusy __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4)) = 18,
    MTRErrorCodeNotFound __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4)) = 19
};

#define MTRMaxErrorCode MTRErrorCodeNotFound

enum MTRInteractionErrorCode : NSInteger;
typedef enum MTRInteractionErrorCode MTRInteractionErrorCode;

enum __attribute__((ns_error_domain(MTRInteractionErrorDomain))) __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1)) MTRInteractionErrorCode : NSInteger {
    MTRInteractionErrorCodeFailure = 1,
    MTRInteractionErrorCodeInvalidSubscription = 125,
    MTRInteractionErrorCodeUnsupportedAccess = 126,
    MTRInteractionErrorCodeUnsupportedEndpoint = 127,
    MTRInteractionErrorCodeInvalidAction = 128,
    MTRInteractionErrorCodeUnsupportedCommand = 129,
    MTRInteractionErrorCodeInvalidCommand = 133,
    MTRInteractionErrorCodeUnsupportedAttribute = 134,
    MTRInteractionErrorCodeConstraintError = 135,
    MTRInteractionErrorCodeUnsupportedWrite = 136,
    MTRInteractionErrorCodeResourceExhausted = 137,
    MTRInteractionErrorCodeNotFound = 139,
    MTRInteractionErrorCodeUnreportableAttribute = 140,
    MTRInteractionErrorCodeInvalidDataType = 141,
    MTRInteractionErrorCodeUnsupportedRead = 143,
    MTRInteractionErrorCodeDataVersionMismatch = 146,
    MTRInteractionErrorCodeTimeout = 148,
    MTRInteractionErrorCodeBusy = 156,
    MTRInteractionErrorCodeAccessRestricted __attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), macos(26.0), watchos(26.0), tvos(26.0)) = 157,
    MTRInteractionErrorCodeUnsupportedCluster = 195,
    MTRInteractionErrorCodeNoUpstreamSubscription = 197,
    MTRInteractionErrorCodeNeedsTimedInteraction = 198,
    MTRInteractionErrorCodeUnsupportedEvent = 199,
    MTRInteractionErrorCodePathsExhausted = 200,
    MTRInteractionErrorCodeTimedRequestMismatch = 201,
    MTRInteractionErrorCodeFailsafeRequired = 202,
    MTRInteractionErrorCodeInvalidInState __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6)) = 203,
    MTRInteractionErrorCodeNoCommandResponse __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6)) = 204,
    MTRInteractionErrorCodeDynamicConstraintError __attribute__((visibility("default"))) __attribute__((unavailable)) = 207,
    MTRInteractionErrorCodeInvalidTransportType __attribute__((visibility("default"))) __attribute__((unavailable)) = 209
};

#ifdef __cplusplus
}
#endif
