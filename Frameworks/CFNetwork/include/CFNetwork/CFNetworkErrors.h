#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFString.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of errors of CFNetworkErrors.
__attribute__((visibility("default"))) extern const CFStringRef kCFErrorDomainCFNetwork API_AVAILABLE(macos(10.5));
/// The domain of errors that are numbers of Windows' sockets.
__attribute__((visibility("default"))) extern const CFStringRef kCFErrorDomainWinSock API_AVAILABLE(macos(10.5));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFNetworkErrors : int;
/// The errors in the domain kCFErrorDomainCFNetwork. Those from -996 to -4000 are also Foundation's, with names that begin with NSURLError.
typedef enum CFNetworkErrors CFNetworkErrors;

enum CFNetworkErrors : int {
    /// There is no host of that name.
    kCFHostErrorHostNotFound = 1,
    /// The name couldn't be looked up; kCFGetAddrInfoFailureKey has the reason.
    kCFHostErrorUnknown = 2,
    /// The SOCKS server doesn't know the client's version.
    kCFSOCKSErrorUnknownClientVersion = 100,
    /// The SOCKS server has a version that isn't supported.
    kCFSOCKSErrorUnsupportedServerVersion = 101,
    /// The SOCKS 4 server refused the request.
    kCFSOCKS4ErrorRequestFailed = 110,
    /// The SOCKS 4 server couldn't ask the client who the user is.
    kCFSOCKS4ErrorIdentdFailed = 111,
    /// The client gave the SOCKS 4 server another user than the program did.
    kCFSOCKS4ErrorIdConflict = 112,
    /// The SOCKS 4 server gave an unknown answer.
    kCFSOCKS4ErrorUnknownStatusCode = 113,
    /// The SOCKS 5 connection was in a state that doesn't allow the request.
    kCFSOCKS5ErrorBadState = 120,
    /// The SOCKS 5 server gave an address of an unknown kind.
    kCFSOCKS5ErrorBadResponseAddr = 121,
    /// The SOCKS 5 server refused the name or the password.
    kCFSOCKS5ErrorBadCredentials = 122,
    /// The SOCKS 5 server wants a method that isn't supported.
    kCFSOCKS5ErrorUnsupportedNegotiationMethod = 123,
    /// The SOCKS 5 server accepts none of the client's methods.
    kCFSOCKS5ErrorNoAcceptableMethod = 124,
    /// The FTP server gave an answer that didn't fit; kCFFTPStatusCodeKey has it.
    kCFFTPErrorUnexpectedStatusCode = 200,
    /// The server asks for a method of authentication that isn't supported.
    kCFErrorHTTPAuthenticationTypeUnsupported = 300,
    /// The server refused the password.
    kCFErrorHTTPBadCredentials = 301,
    /// The connection ended before the response.
    kCFErrorHTTPConnectionLost = 302,
    /// The response isn't HTTP.
    kCFErrorHTTPParseFailure = 303,
    /// The server sent the request on too many times.
    kCFErrorHTTPRedirectionLoopDetected = 304,
    /// The URL can't be asked for.
    kCFErrorHTTPBadURL = 305,
    /// The proxy couldn't be reached.
    kCFErrorHTTPProxyConnectionFailure = 306,
    /// The proxy refused the password.
    kCFErrorHTTPBadProxyCredentials = 307,
    /// The script that chooses the proxy failed.
    kCFErrorPACFileError = 308,
    /// The script that chooses the proxy needs a password.
    kCFErrorPACFileAuth = 309,
    /// The proxy for HTTPS couldn't be reached.
    kCFErrorHTTPSProxyConnectionFailure = 310,
    /// The proxy for HTTPS didn't open the connection.
    kCFStreamErrorHTTPSProxyFailureUnexpectedResponseToCONNECTMethod = 311,
    /// Another process has the background session.
    kCFURLErrorBackgroundSessionInUseByAnotherProcess = -996,
    /// The background session was lost.
    kCFURLErrorBackgroundSessionWasDisconnected = -997,
    /// Something failed that has no number of its own.
    kCFURLErrorUnknown = -998,
    /// The load was cancelled.
    kCFURLErrorCancelled = -999,
    /// The URL is malformed.
    kCFURLErrorBadURL = -1000,
    /// The time was over.
    kCFURLErrorTimedOut = -1001,
    /// The URL has a scheme that can't be loaded.
    kCFURLErrorUnsupportedURL = -1002,
    /// There is no host of that name.
    kCFURLErrorCannotFindHost = -1003,
    /// The host didn't accept the connection.
    kCFURLErrorCannotConnectToHost = -1004,
    /// The connection ended in the middle of the load.
    kCFURLErrorNetworkConnectionLost = -1005,
    /// The name couldn't be looked up.
    kCFURLErrorDNSLookupFailed = -1006,
    /// The server sent the request on too many times.
    kCFURLErrorHTTPTooManyRedirects = -1007,
    /// The resource can't be had.
    kCFURLErrorResourceUnavailable = -1008,
    /// There is no connection to the network.
    kCFURLErrorNotConnectedToInternet = -1009,
    /// The server sent the request on to nowhere.
    kCFURLErrorRedirectToNonExistentLocation = -1010,
    /// The response makes no sense.
    kCFURLErrorBadServerResponse = -1011,
    /// The user gave no password.
    kCFURLErrorUserCancelledAuthentication = -1012,
    /// The resource needs a password.
    kCFURLErrorUserAuthenticationRequired = -1013,
    /// The server promised a body and sent nothing.
    kCFURLErrorZeroByteResource = -1014,
    /// The body's content encoding is broken.
    kCFURLErrorCannotDecodeRawData = -1015,
    /// The body's content encoding isn't known.
    kCFURLErrorCannotDecodeContentData = -1016,
    /// The response can't be read.
    kCFURLErrorCannotParseResponse = -1017,
    /// The network would be a foreign one, which the user doesn't allow.
    kCFURLErrorInternationalRoamingOff = -1018,
    /// A telephone call keeps the network busy.
    kCFURLErrorCallIsActive = -1019,
    /// The cellular network doesn't allow data.
    kCFURLErrorDataNotAllowed = -1020,
    /// The body had to be sent again, and its stream couldn't be.
    kCFURLErrorRequestBodyStreamExhausted = -1021,
    /// The program's settings don't allow a connection without TLS.
    kCFURLErrorAppTransportSecurityRequiresSecureConnection = -1022,
    /// There is no such file.
    kCFURLErrorFileDoesNotExist = -1100,
    /// The file is a folder.
    kCFURLErrorFileIsDirectory = -1101,
    /// The file may not be read.
    kCFURLErrorNoPermissionsToReadFile = -1102,
    /// The body is longer than allowed.
    kCFURLErrorDataLengthExceedsMaximum = -1103,
    /// The file is outside of where the program may read.
    kCFURLErrorFileOutsideSafeArea = -1104,
    /// TLS couldn't be set up.
    kCFURLErrorSecureConnectionFailed = -1200,
    /// The server's certificate has expired.
    kCFURLErrorServerCertificateHasBadDate = -1201,
    /// The server's certificate isn't trusted.
    kCFURLErrorServerCertificateUntrusted = -1202,
    /// The server's certificate comes from an unknown authority.
    kCFURLErrorServerCertificateHasUnknownRoot = -1203,
    /// The server's certificate isn't valid yet.
    kCFURLErrorServerCertificateNotYetValid = -1204,
    /// The server refused the client's certificate.
    kCFURLErrorClientCertificateRejected = -1205,
    /// The server wants a certificate of the client.
    kCFURLErrorClientCertificateRequired = -1206,
    /// The resource may only come from the cache, and isn't there.
    kCFURLErrorCannotLoadFromNetwork = -2000,
    /// The downloaded file couldn't be made.
    kCFURLErrorCannotCreateFile = -3000,
    /// The downloaded file couldn't be opened.
    kCFURLErrorCannotOpenFile = -3001,
    /// The downloaded file couldn't be closed.
    kCFURLErrorCannotCloseFile = -3002,
    /// The downloaded file couldn't be written.
    kCFURLErrorCannotWriteToFile = -3003,
    /// The downloaded file couldn't be removed.
    kCFURLErrorCannotRemoveFile = -3004,
    /// The downloaded file couldn't be moved.
    kCFURLErrorCannotMoveFile = -3005,
    /// Decoding a download failed in the middle.
    kCFURLErrorDownloadDecodingFailedMidStream = -3006,
    /// Decoding a download failed at its end.
    kCFURLErrorDownloadDecodingFailedToComplete = -3007,
    /// The file with the cookies can't be read.
    kCFHTTPCookieCannotParseCookieFile = -4000,
    /// Something about a service failed that has no number of its own.
    kCFNetServiceErrorUnknown = -72000L,
    /// Another service has the name.
    kCFNetServiceErrorCollision = -72001L,
    /// There is no such service.
    kCFNetServiceErrorNotFound = -72002L,
    /// The object is busy with an earlier request.
    kCFNetServiceErrorInProgress = -72003L,
    /// A value wasn't allowed.
    kCFNetServiceErrorBadArgument = -72004L,
    /// The work was cancelled.
    kCFNetServiceErrorCancel = -72005L,
    /// The object can't be used any more.
    kCFNetServiceErrorInvalid = -72006L,
    /// The time was over.
    kCFNetServiceErrorTimeout = -72007L,
    /// The daemon failed; kCFDNSServiceFailureKey has its number.
    kCFNetServiceErrorDNSServiceFailure = -73000L
};
#else
typedef int CFNetworkErrors;

enum {
    /// There is no host of that name.
    kCFHostErrorHostNotFound = 1,
    /// The name couldn't be looked up; kCFGetAddrInfoFailureKey has the reason.
    kCFHostErrorUnknown = 2,
    /// The SOCKS server doesn't know the client's version.
    kCFSOCKSErrorUnknownClientVersion = 100,
    /// The SOCKS server has a version that isn't supported.
    kCFSOCKSErrorUnsupportedServerVersion = 101,
    /// The SOCKS 4 server refused the request.
    kCFSOCKS4ErrorRequestFailed = 110,
    /// The SOCKS 4 server couldn't ask the client who the user is.
    kCFSOCKS4ErrorIdentdFailed = 111,
    /// The client gave the SOCKS 4 server another user than the program did.
    kCFSOCKS4ErrorIdConflict = 112,
    /// The SOCKS 4 server gave an unknown answer.
    kCFSOCKS4ErrorUnknownStatusCode = 113,
    /// The SOCKS 5 connection was in a state that doesn't allow the request.
    kCFSOCKS5ErrorBadState = 120,
    /// The SOCKS 5 server gave an address of an unknown kind.
    kCFSOCKS5ErrorBadResponseAddr = 121,
    /// The SOCKS 5 server refused the name or the password.
    kCFSOCKS5ErrorBadCredentials = 122,
    /// The SOCKS 5 server wants a method that isn't supported.
    kCFSOCKS5ErrorUnsupportedNegotiationMethod = 123,
    /// The SOCKS 5 server accepts none of the client's methods.
    kCFSOCKS5ErrorNoAcceptableMethod = 124,
    /// The FTP server gave an answer that didn't fit; kCFFTPStatusCodeKey has it.
    kCFFTPErrorUnexpectedStatusCode = 200,
    /// The server asks for a method of authentication that isn't supported.
    kCFErrorHTTPAuthenticationTypeUnsupported = 300,
    /// The server refused the password.
    kCFErrorHTTPBadCredentials = 301,
    /// The connection ended before the response.
    kCFErrorHTTPConnectionLost = 302,
    /// The response isn't HTTP.
    kCFErrorHTTPParseFailure = 303,
    /// The server sent the request on too many times.
    kCFErrorHTTPRedirectionLoopDetected = 304,
    /// The URL can't be asked for.
    kCFErrorHTTPBadURL = 305,
    /// The proxy couldn't be reached.
    kCFErrorHTTPProxyConnectionFailure = 306,
    /// The proxy refused the password.
    kCFErrorHTTPBadProxyCredentials = 307,
    /// The script that chooses the proxy failed.
    kCFErrorPACFileError = 308,
    /// The script that chooses the proxy needs a password.
    kCFErrorPACFileAuth = 309,
    /// The proxy for HTTPS couldn't be reached.
    kCFErrorHTTPSProxyConnectionFailure = 310,
    /// The proxy for HTTPS didn't open the connection.
    kCFStreamErrorHTTPSProxyFailureUnexpectedResponseToCONNECTMethod = 311,
    /// Another process has the background session.
    kCFURLErrorBackgroundSessionInUseByAnotherProcess = -996,
    /// The background session was lost.
    kCFURLErrorBackgroundSessionWasDisconnected = -997,
    /// Something failed that has no number of its own.
    kCFURLErrorUnknown = -998,
    /// The load was cancelled.
    kCFURLErrorCancelled = -999,
    /// The URL is malformed.
    kCFURLErrorBadURL = -1000,
    /// The time was over.
    kCFURLErrorTimedOut = -1001,
    /// The URL has a scheme that can't be loaded.
    kCFURLErrorUnsupportedURL = -1002,
    /// There is no host of that name.
    kCFURLErrorCannotFindHost = -1003,
    /// The host didn't accept the connection.
    kCFURLErrorCannotConnectToHost = -1004,
    /// The connection ended in the middle of the load.
    kCFURLErrorNetworkConnectionLost = -1005,
    /// The name couldn't be looked up.
    kCFURLErrorDNSLookupFailed = -1006,
    /// The server sent the request on too many times.
    kCFURLErrorHTTPTooManyRedirects = -1007,
    /// The resource can't be had.
    kCFURLErrorResourceUnavailable = -1008,
    /// There is no connection to the network.
    kCFURLErrorNotConnectedToInternet = -1009,
    /// The server sent the request on to nowhere.
    kCFURLErrorRedirectToNonExistentLocation = -1010,
    /// The response makes no sense.
    kCFURLErrorBadServerResponse = -1011,
    /// The user gave no password.
    kCFURLErrorUserCancelledAuthentication = -1012,
    /// The resource needs a password.
    kCFURLErrorUserAuthenticationRequired = -1013,
    /// The server promised a body and sent nothing.
    kCFURLErrorZeroByteResource = -1014,
    /// The body's content encoding is broken.
    kCFURLErrorCannotDecodeRawData = -1015,
    /// The body's content encoding isn't known.
    kCFURLErrorCannotDecodeContentData = -1016,
    /// The response can't be read.
    kCFURLErrorCannotParseResponse = -1017,
    /// The network would be a foreign one, which the user doesn't allow.
    kCFURLErrorInternationalRoamingOff = -1018,
    /// A telephone call keeps the network busy.
    kCFURLErrorCallIsActive = -1019,
    /// The cellular network doesn't allow data.
    kCFURLErrorDataNotAllowed = -1020,
    /// The body had to be sent again, and its stream couldn't be.
    kCFURLErrorRequestBodyStreamExhausted = -1021,
    /// The program's settings don't allow a connection without TLS.
    kCFURLErrorAppTransportSecurityRequiresSecureConnection = -1022,
    /// There is no such file.
    kCFURLErrorFileDoesNotExist = -1100,
    /// The file is a folder.
    kCFURLErrorFileIsDirectory = -1101,
    /// The file may not be read.
    kCFURLErrorNoPermissionsToReadFile = -1102,
    /// The body is longer than allowed.
    kCFURLErrorDataLengthExceedsMaximum = -1103,
    /// The file is outside of where the program may read.
    kCFURLErrorFileOutsideSafeArea = -1104,
    /// TLS couldn't be set up.
    kCFURLErrorSecureConnectionFailed = -1200,
    /// The server's certificate has expired.
    kCFURLErrorServerCertificateHasBadDate = -1201,
    /// The server's certificate isn't trusted.
    kCFURLErrorServerCertificateUntrusted = -1202,
    /// The server's certificate comes from an unknown authority.
    kCFURLErrorServerCertificateHasUnknownRoot = -1203,
    /// The server's certificate isn't valid yet.
    kCFURLErrorServerCertificateNotYetValid = -1204,
    /// The server refused the client's certificate.
    kCFURLErrorClientCertificateRejected = -1205,
    /// The server wants a certificate of the client.
    kCFURLErrorClientCertificateRequired = -1206,
    /// The resource may only come from the cache, and isn't there.
    kCFURLErrorCannotLoadFromNetwork = -2000,
    /// The downloaded file couldn't be made.
    kCFURLErrorCannotCreateFile = -3000,
    /// The downloaded file couldn't be opened.
    kCFURLErrorCannotOpenFile = -3001,
    /// The downloaded file couldn't be closed.
    kCFURLErrorCannotCloseFile = -3002,
    /// The downloaded file couldn't be written.
    kCFURLErrorCannotWriteToFile = -3003,
    /// The downloaded file couldn't be removed.
    kCFURLErrorCannotRemoveFile = -3004,
    /// The downloaded file couldn't be moved.
    kCFURLErrorCannotMoveFile = -3005,
    /// Decoding a download failed in the middle.
    kCFURLErrorDownloadDecodingFailedMidStream = -3006,
    /// Decoding a download failed at its end.
    kCFURLErrorDownloadDecodingFailedToComplete = -3007,
    /// The file with the cookies can't be read.
    kCFHTTPCookieCannotParseCookieFile = -4000,
    /// Something about a service failed that has no number of its own.
    kCFNetServiceErrorUnknown = -72000L,
    /// Another service has the name.
    kCFNetServiceErrorCollision = -72001L,
    /// There is no such service.
    kCFNetServiceErrorNotFound = -72002L,
    /// The object is busy with an earlier request.
    kCFNetServiceErrorInProgress = -72003L,
    /// A value wasn't allowed.
    kCFNetServiceErrorBadArgument = -72004L,
    /// The work was cancelled.
    kCFNetServiceErrorCancel = -72005L,
    /// The object can't be used any more.
    kCFNetServiceErrorInvalid = -72006L,
    /// The time was over.
    kCFNetServiceErrorTimeout = -72007L,
    /// The daemon failed; kCFDNSServiceFailureKey has its number.
    kCFNetServiceErrorDNSServiceFailure = -73000L
};
#endif
/// The URL that failed, in an error's information.
__attribute__((visibility("default"))) extern const CFStringRef kCFURLErrorFailingURLErrorKey API_AVAILABLE(macos(10.5));
/// The text of the URL that failed, in an error's information.
__attribute__((visibility("default"))) extern const CFStringRef kCFURLErrorFailingURLStringErrorKey API_AVAILABLE(macos(10.5));
/// The number that getaddrinfo() returned, in an error's information.
__attribute__((visibility("default"))) extern const CFStringRef kCFGetAddrInfoFailureKey API_AVAILABLE(macos(10.5));
/// The SOCKS server's answer, in an error's information.
__attribute__((visibility("default"))) extern const CFStringRef kCFSOCKSStatusCodeKey API_AVAILABLE(macos(10.5));
/// The SOCKS server's version, in an error's information.
__attribute__((visibility("default"))) extern const CFStringRef kCFSOCKSVersionKey API_AVAILABLE(macos(10.5));
/// The method that the SOCKS server wants, in an error's information.
__attribute__((visibility("default"))) extern const CFStringRef kCFSOCKSNegotiationMethodKey API_AVAILABLE(macos(10.5));
/// The number of `<dns_sd.h>`, in an error's information.
__attribute__((visibility("default"))) extern const CFStringRef kCFDNSServiceFailureKey API_AVAILABLE(macos(10.5));
/// The FTP server's reply code, in an error's information.
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPStatusCodeKey API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
