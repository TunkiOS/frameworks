/* What goes wrong when a URL is loaded. See "URL Loading System Error
 * Codes" in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLERROR_H
#define _SYSROOT_NS_URLERROR_H

#include <Foundation/NSError.h>
#include <Foundation/NSObjCRuntime.h>

@class NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT const NSErrorDomain NSURLErrorDomain;

/* Keys of the errors' -userInfo: the URL, as a URL and as a string, the
 * certificate that was not trusted, and reasons, listed below. */
FOUNDATION_EXPORT NSString *const NSURLErrorFailingURLErrorKey;
FOUNDATION_EXPORT NSString *const NSURLErrorFailingURLStringErrorKey;
FOUNDATION_EXPORT NSString *const NSErrorFailingURLStringKey
    __attribute__((__availability__(swift, unavailable, message = "Use NSURLErrorFailingURLStringErrorKey")));
FOUNDATION_EXPORT NSString *const NSURLErrorFailingURLPeerTrustErrorKey;
FOUNDATION_EXPORT NSString *const NSURLErrorBackgroundTaskCancelledReasonKey;
FOUNDATION_EXPORT const NSErrorUserInfoKey NSURLErrorNetworkUnavailableReasonKey;

/* Why the system stopped a background task. */
NS_ENUM(NSInteger) {
    NSURLErrorCancelledReasonUserForceQuitApplication = 0,
    NSURLErrorCancelledReasonBackgroundUpdatesDisabled = 1,
    NSURLErrorCancelledReasonInsufficientSystemResources = 2
};

/* Why the request was not allowed the network there was. Swift's is
 * URLError.NetworkUnavailableReason. */
typedef NS_ENUM(NSInteger, NSURLErrorNetworkUnavailableReason) {
    NSURLErrorNetworkUnavailableReasonCellular = 0,
    NSURLErrorNetworkUnavailableReasonExpensive = 1,
    NSURLErrorNetworkUnavailableReasonConstrained = 2,
    NSURLErrorNetworkUnavailableReasonUltraConstrained = 3
} NS_REFINED_FOR_SWIFT;

NS_ERROR_ENUM(NSURLErrorDomain) {
    NSURLErrorUnknown = -1,

    /* The task or its session. */
    NSURLErrorBackgroundSessionRequiresSharedContainer = -995,
    NSURLErrorBackgroundSessionInUseByAnotherProcess = -996,
    NSURLErrorBackgroundSessionWasDisconnected = -997,
    NSURLErrorCancelled = -999,

    /* The address, the way there, and what came back. */
    NSURLErrorBadURL = -1000,
    NSURLErrorTimedOut = -1001,
    NSURLErrorUnsupportedURL = -1002,
    NSURLErrorCannotFindHost = -1003,
    NSURLErrorCannotConnectToHost = -1004,
    NSURLErrorNetworkConnectionLost = -1005,
    NSURLErrorDNSLookupFailed = -1006,
    NSURLErrorHTTPTooManyRedirects = -1007,
    NSURLErrorResourceUnavailable = -1008,
    NSURLErrorNotConnectedToInternet = -1009,
    NSURLErrorRedirectToNonExistentLocation = -1010,
    NSURLErrorBadServerResponse = -1011,
    NSURLErrorUserCancelledAuthentication = -1012,
    NSURLErrorUserAuthenticationRequired = -1013,
    NSURLErrorZeroByteResource = -1014,
    NSURLErrorCannotDecodeRawData = -1015,
    NSURLErrorCannotDecodeContentData = -1016,
    NSURLErrorCannotParseResponse = -1017,
    NSURLErrorInternationalRoamingOff = -1018,
    NSURLErrorCallIsActive = -1019,
    NSURLErrorDataNotAllowed = -1020,
    NSURLErrorRequestBodyStreamExhausted = -1021,
    NSURLErrorAppTransportSecurityRequiresSecureConnection = -1022,

    /* Files. */
    NSURLErrorFileDoesNotExist = -1100,
    NSURLErrorFileIsDirectory = -1101,
    NSURLErrorNoPermissionsToReadFile = -1102,
    NSURLErrorDataLengthExceedsMaximum = -1103,
    NSURLErrorFileOutsideSafeArea = -1104,

    /* Certificates and encryption. */
    NSURLErrorSecureConnectionFailed = -1200,
    NSURLErrorServerCertificateHasBadDate = -1201,
    NSURLErrorServerCertificateUntrusted = -1202,
    NSURLErrorServerCertificateHasUnknownRoot = -1203,
    NSURLErrorServerCertificateNotYetValid = -1204,
    NSURLErrorClientCertificateRejected = -1205,
    NSURLErrorClientCertificateRequired = -1206,

    /* Only a cached answer was asked for, and there was none. */
    NSURLErrorCannotLoadFromNetwork = -2000,

    /* Writing a download. */
    NSURLErrorCannotCreateFile = -3000,
    NSURLErrorCannotOpenFile = -3001,
    NSURLErrorCannotCloseFile = -3002,
    NSURLErrorCannotWriteToFile = -3003,
    NSURLErrorCannotRemoveFile = -3004,
    NSURLErrorCannotMoveFile = -3005,
    NSURLErrorDownloadDecodingFailedMidStream = -3006,
    NSURLErrorDownloadDecodingFailedToComplete = -3007
};

NS_ASSUME_NONNULL_END

#endif
