#pragma once
#include <os/availability.h>
#include <stdio.h>
#include <stdint.h>
#include <CoreServices/CoreServices.h>
#include <IOBluetooth/IOBluetoothUserLib.h>

typedef int32_t OBEXError;

#ifdef __cplusplus
extern "C" {
#endif

enum OBEXErrorCodes {
    kOBEXErrorRangeMin = -21850,
    kOBEXErrorRangeMax = -21899,
    kOBEXSuccess = 0,
    kOBEXGeneralError = -21850,
    kOBEXNoResourcesError = -21851,
    kOBEXUnsupportedError = -21852,
    kOBEXInternalError = -21853,
    kOBEXBadArgumentError = -21854,
    kOBEXTimeoutError = -21855,
    kOBEXBadRequestError = -21856,
    kOBEXCancelledError = -21857,
    kOBEXForbiddenError = -21858,
    kOBEXUnauthorizedError = -21859,
    kOBEXNotAcceptableError = -21860,
    kOBEXConflictError = -21861,
    kOBEXMethodNotAllowedError = -21862,
    kOBEXNotFoundError = -21863,
    kOBEXNotImplementedError = -21864,
    kOBEXPreconditionFailedError = -21865,
    kOBEXSessionBusyError = -21875,
    kOBEXSessionNotConnectedError = -21876,
    kOBEXSessionBadRequestError = -21877,
    kOBEXSessionBadResponseError = -21878,
    kOBEXSessionNoTransportError = -21879,
    kOBEXSessionTransportDiedError = -21880,
    kOBEXSessionTimeoutError = -21881,
    kOBEXSessionAlreadyConnectedError = -21882
};

enum OBEXHeaderIdentifiers {
    kOBEXHeaderIDName = 1,
    kOBEXHeaderIDDescription = 5,
    kOBEXHeaderIDReservedRangeStart = 16,
    kOBEXHeaderIDReservedRangeEnd = 47,
    kOBEXHeaderIDUserDefinedRangeStart = 48,
    kOBEXHeaderIDUserDefinedRangeEnd = 63,
    kOBEXHeaderIDType = 66,
    kOBEXHeaderIDTimeISO = 68,
    kOBEXHeaderIDTarget = 70,
    kOBEXHeaderIDHTTP = 71,
    kOBEXHeaderIDBody = 72,
    kOBEXHeaderIDEndOfBody = 73,
    kOBEXHeaderIDWho = 74,
    kOBEXHeaderIDAppParameters = 76,
    kOBEXHeaderIDAuthorizationChallenge = 77,
    kOBEXHeaderIDAuthorizationResponse = 78,
    kOBEXHeaderIDObjectClass = 79,
    kOBEXHeaderIDCount = 192,
    kOBEXHeaderIDLength = 195,
    kOBEXHeaderIDTime4Byte = 196,
    kOBEXHeaderIDConnectionID = 203,
    kOBEXHeaderIDOBEX13WANUUID = 80,
    kOBEXHeaderIDOBEX13ObjectClass = 81,
    kOBEXHeaderIDOBEX13SessionParameters = 82,
    kOBEXHeaderIDOBEX13SessionSequenceNumber = 147,
    kOBEXHeaderIDOBEX13CreatorID = 207
};

enum OBEXOpCodeResponseValues {
    kOBEXResponseCodeReservedRangeStart = 0,
    kOBEXResponseCodeReservedRangeEnd = 15,
    kOBEXResponseCodeContinue = 16,
    kOBEXResponseCodeContinueWithFinalBit = 144,
    kOBEXResponseCodeSuccess = 32,
    kOBEXResponseCodeSuccessWithFinalBit = 160,
    kOBEXResponseCodeCreated = 33,
    kOBEXResponseCodeCreatedWithFinalBit = 161,
    kOBEXResponseCodeAccepted = 34,
    kOBEXResponseCodeAcceptedWithFinalBit = 162,
    kOBEXResponseCodeNonAuthoritativeInfo = 35,
    kOBEXResponseCodeNonAuthoritativeInfoWithFinalBit = 163,
    kOBEXResponseCodeNoContent = 36,
    kOBEXResponseCodeNoContentWithFinalBit = 164,
    kOBEXResponseCodeResetContent = 37,
    kOBEXResponseCodeResetContentWithFinalBit = 165,
    kOBEXResponseCodePartialContent = 38,
    kOBEXResponseCodePartialContentWithFinalBit = 166,
    kOBEXResponseCodeMultipleChoices = 48,
    kOBEXResponseCodeMultipleChoicesWithFinalBit = 176,
    kOBEXResponseCodeMovedPermanently = 49,
    kOBEXResponseCodeMovedPermanentlyWithFinalBit = 177,
    kOBEXResponseCodeMovedTemporarily = 50,
    kOBEXResponseCodeMovedTemporarilyWithFinalBit = 178,
    kOBEXResponseCodeSeeOther = 51,
    kOBEXResponseCodeSeeOtherWithFinalBit = 179,
    kOBEXResponseCodeNotModified = 52,
    kOBEXResponseCodeNotModifiedWithFinalBit = 180,
    kOBEXResponseCodeUseProxy = 53,
    kOBEXResponseCodeUseProxyWithFinalBit = 181,
    kOBEXResponseCodeBadRequest = 64,
    kOBEXResponseCodeBadRequestWithFinalBit = 192,
    kOBEXResponseCodeUnauthorized = 65,
    kOBEXResponseCodeUnauthorizedWithFinalBit = 193,
    kOBEXResponseCodePaymentRequired = 66,
    kOBEXResponseCodePaymentRequiredWithFinalBit = 194,
    kOBEXResponseCodeForbidden = 67,
    kOBEXResponseCodeForbiddenWithFinalBit = 195,
    kOBEXResponseCodeNotFound = 68,
    kOBEXResponseCodeNotFoundWithFinalBit = 196,
    kOBEXResponseCodeMethodNotAllowed = 69,
    kOBEXResponseCodeMethodNotAllowedWithFinalBit = 197,
    kOBEXResponseCodeNotAcceptable = 70,
    kOBEXResponseCodeNotAcceptableWithFinalBit = 198,
    kOBEXResponseCodeProxyAuthenticationRequired = 71,
    kOBEXResponseCodeProxyAuthenticationRequiredWithFinalBit = 199,
    kOBEXResponseCodeRequestTimeOut = 72,
    kOBEXResponseCodeRequestTimeOutWithFinalBit = 200,
    kOBEXResponseCodeConflict = 73,
    kOBEXResponseCodeConflictWithFinalBit = 201,
    kOBEXResponseCodeGone = 74,
    kOBEXResponseCodeGoneWithFinalBit = 202,
    kOBEXResponseCodeLengthRequired = 75,
    kOBEXResponseCodeLengthRequiredFinalBit = 203,
    kOBEXResponseCodePreconditionFailed = 76,
    kOBEXResponseCodePreconditionFailedWithFinalBit = 204,
    kOBEXResponseCodeRequestedEntityTooLarge = 77,
    kOBEXResponseCodeRequestedEntityTooLargeWithFinalBit = 205,
    kOBEXResponseCodeRequestURLTooLarge = 78,
    kOBEXResponseCodeRequestURLTooLargeWithFinalBit = 206,
    kOBEXResponseCodeUnsupportedMediaType = 79,
    kOBEXResponseCodeUnsupportedMediaTypeWithFinalBit = 207,
    kOBEXResponseCodeInternalServerError = 80,
    kOBEXResponseCodeInternalServerErrorWithFinalBit = 208,
    kOBEXResponseCodeNotImplemented = 81,
    kOBEXResponseCodeNotImplementedWithFinalBit = 209,
    kOBEXResponseCodeBadGateway = 82,
    kOBEXResponseCodeBadGatewayWithFinalBit = 210,
    kOBEXResponseCodeServiceUnavailable = 83,
    kOBEXResponseCodeServiceUnavailableWithFinalBit = 211,
    kOBEXResponseCodeGatewayTimeout = 84,
    kOBEXResponseCodeGatewayTimeoutWithFinalBit = 212,
    kOBEXResponseCodeHTTPVersionNotSupported = 85,
    kOBEXResponseCodeHTTPVersionNotSupportedWithFinalBit = 213,
    kOBEXResponseCodeDatabaseFull = 96,
    kOBEXResponseCodeDatabaseFullWithFinalBit = 224,
    kOBEXResponseCodeDatabaseLocked = 97,
    kOBEXResponseCodeDatabaseLockedWithFinalBit = 225
};

enum OBEXOpCodeCommandValues {
    kOBEXOpCodeReserved = 4,
    kOBEXOpCodeConnect = 128,
    kOBEXOpCodeDisconnect = 129,
    kOBEXOpCodePut = 2,
    kOBEXOpCodePutWithHighBitSet = 130,
    kOBEXOpCodeGet = 3,
    kOBEXOpCodeGetWithHighBitSet = 131,
    kOBEXOpCodeReservedWithHighBitSet = 132,
    kOBEXOpCodeSetPath = 133,
    kOBEXOpCodeAbort = 255,
    kOBEXOpCodeReservedRangeStart = 6,
    kOBEXOpCodeReservedRangeEnd = 15,
    kOBEXOpCodeUserDefinedStart = 16,
    kOBEXOpCodeUserDefinedEnd = 31
};

enum OBEXConnectFlagValues {
    kOBEXConnectFlagNone = (0 << 0L),
    kOBEXConnectFlagSupportMultipleItLMPConnections = (1 << 0L),
    kOBEXConnectFlag1Reserved = (1 << 1L),
    kOBEXConnectFlag2Reserved = (1 << 2L),
    kOBEXConnectFlag3Reserved = (1 << 3L),
    kOBEXConnectFlag4Reserved = (1 << 4L),
    kOBEXConnectFlag5Reserved = (1 << 5L),
    kOBEXConnectFlag6Reserved = (1 << 6L),
    kOBEXConnectFlag7Reserved = (1 << 7L)
};

enum OBEXPutFlagValues {
    kOBEXPutFlagNone = (0 << 0L),
    kOBEXPutFlagGoToParentDirFirst = (1 << 0L),
    kOBEXPutFlagDontCreateDirectory = (1 << 1L),
    kOBEXPutFlag2Reserved = (1 << 2L),
    kOBEXPutFlag3Reserved = (1 << 3L),
    kOBEXPutFlag4Reserved = (1 << 4L),
    kOBEXPutFlag5Reserved = (1 << 5L),
    kOBEXPutFlag6Reserved = (1 << 6L),
    kOBEXPutFlag7Reserved = (1 << 7L)
};

enum OBEXNonceFlagValues {
    kOBEXNonceFlagNone = (0 << 0L),
    kOBEXNonceFlagSendUserIDInResponse = (1 << 0L),
    kOBEXNonceFlagAccessModeReadOnly = (1 << 1L),
    kOBEXNonceFlag2Reserved = (1 << 2L),
    kOBEXNonceFlag3Reserved = (1 << 3L),
    kOBEXNonceFlag4Reserved = (1 << 4L),
    kOBEXNonceFlag5Reserved = (1 << 5L),
    kOBEXNonceFlag6Reserved = (1 << 6L),
    kOBEXNonceFlag7Reserved = (1 << 7L)
};

enum OBEXRealmValues {
    kOBEXRealmASCII = 0,
    kOBEXRealmISO88591 = 1,
    kOBEXRealmISO88592 = 2,
    kOBEXRealmISO88593 = 3,
    kOBEXRealmISO88594 = 4,
    kOBEXRealmISO88595 = 5,
    kOBEXRealmISO88596 = 6,
    kOBEXRealmISO88597 = 7,
    kOBEXRealmISO88598 = 8,
    kOBEXRealmISO88599 = 9,
    kOBEXRealmUNICODE = 255
};

enum OBEXOpCodeSessionValues {
    kOBEXOpCodeCreateSession = 0,
    kOBEXOpCodeCloseSession = 1,
    kOBEXOpCodeSuspendSession = 2,
    kOBEXOpCodeResumeSession = 3,
    kOBEXOpCodeSetTimeout = 4
};

enum OBEXSessionParameterTags {
    kOBEXSessionParameterTagDeviceAddress = 0,
    kOBEXSessionParameterTagNonce = 1,
    kOBEXSessionParameterTagSessionID = 2,
    kOBEXSessionParameterTagNextSequenceNumber = 3,
    kOBEXSessionParameterTagTimeout = 4,
    kOBEXSessionParameterTagSessionOpcode = 5
};

enum OBEXVersions {
    kOBEXVersion10 = 16
};
typedef uint8_t OBEXHeaderIdentifier;
typedef uint8_t OBEXVersion;
typedef uint8_t OBEXFlags;
typedef uint8_t OBEXOpCode;
typedef uint8_t OBEXConstants;
typedef uint16_t OBEXMaxPacketLength;
struct OpaqueOBEXSessionRef;
typedef struct OpaqueOBEXSessionRef *OBEXSessionRef;
struct OBEXConnectCommandResponseData;
typedef struct OBEXConnectCommandResponseData OBEXConnectCommandResponseData;

struct OBEXConnectCommandResponseData {
    OBEXOpCode serverResponseOpCode;
    void *headerDataPtr;
    size_t headerDataLength;
    OBEXMaxPacketLength maxPacketSize;
    OBEXVersion version;
    OBEXFlags flags;
};
struct OBEXDisconnectCommandResponseData;
typedef struct OBEXDisconnectCommandResponseData OBEXDisconnectCommandResponseData;

struct OBEXDisconnectCommandResponseData {
    OBEXOpCode serverResponseOpCode;
    void *headerDataPtr;
    size_t headerDataLength;
};
struct OBEXPutCommandResponseData;
typedef struct OBEXPutCommandResponseData OBEXPutCommandResponseData;

struct OBEXPutCommandResponseData {
    OBEXOpCode serverResponseOpCode;
    void *headerDataPtr;
    size_t headerDataLength;
};
struct OBEXGetCommandResponseData;
typedef struct OBEXGetCommandResponseData OBEXGetCommandResponseData;

struct OBEXGetCommandResponseData {
    OBEXOpCode serverResponseOpCode;
    void *headerDataPtr;
    size_t headerDataLength;
};
struct OBEXSetPathCommandResponseData;
typedef struct OBEXSetPathCommandResponseData OBEXSetPathCommandResponseData;

struct OBEXSetPathCommandResponseData {
    OBEXOpCode serverResponseOpCode;
    void *headerDataPtr;
    size_t headerDataLength;
    OBEXFlags flags;
    OBEXConstants constants;
};
struct OBEXAbortCommandResponseData;
typedef struct OBEXAbortCommandResponseData OBEXAbortCommandResponseData;

struct OBEXAbortCommandResponseData {
    OBEXOpCode serverResponseOpCode;
    void *headerDataPtr;
    size_t headerDataLength;
};
struct OBEXConnectCommandData;
typedef struct OBEXConnectCommandData OBEXConnectCommandData;

struct OBEXConnectCommandData {
    void *headerDataPtr;
    size_t headerDataLength;
    OBEXMaxPacketLength maxPacketSize;
    OBEXVersion version;
    OBEXFlags flags;
};
struct OBEXDisconnectCommandData;
typedef struct OBEXDisconnectCommandData OBEXDisconnectCommandData;

struct OBEXDisconnectCommandData {
    void *headerDataPtr;
    size_t headerDataLength;
};
struct OBEXPutCommandData;
typedef struct OBEXPutCommandData OBEXPutCommandData;

struct OBEXPutCommandData {
    void *headerDataPtr;
    size_t headerDataLength;
    size_t bodyDataLeftToSend;
};
struct OBEXGetCommandData;
typedef struct OBEXGetCommandData OBEXGetCommandData;

struct OBEXGetCommandData {
    void *headerDataPtr;
    size_t headerDataLength;
};
struct OBEXSetPathCommandData;
typedef struct OBEXSetPathCommandData OBEXSetPathCommandData;

struct OBEXSetPathCommandData {
    void *headerDataPtr;
    size_t headerDataLength;
    OBEXFlags flags;
    OBEXConstants constants;
};
struct OBEXAbortCommandData;
typedef struct OBEXAbortCommandData OBEXAbortCommandData;

struct OBEXAbortCommandData {
    void *headerDataPtr;
    size_t headerDataLength;
};
struct OBEXErrorData;
typedef struct OBEXErrorData OBEXErrorData;

struct OBEXErrorData {
    OBEXError error;
    void *dataPtr;
    size_t dataLength;
};

enum OBEXSessionEventTypes {
    kOBEXSessionEventTypeConnectCommandResponseReceived = 'OCEC',
    kOBEXSessionEventTypeDisconnectCommandResponseReceived = 'OCED',
    kOBEXSessionEventTypePutCommandResponseReceived = 'OCEP',
    kOBEXSessionEventTypeGetCommandResponseReceived = 'OCEG',
    kOBEXSessionEventTypeSetPathCommandResponseReceived = 'OCES',
    kOBEXSessionEventTypeAbortCommandResponseReceived = 'OCEA',
    kOBEXSessionEventTypeConnectCommandReceived = 'OSEC',
    kOBEXSessionEventTypeDisconnectCommandReceived = 'OSED',
    kOBEXSessionEventTypePutCommandReceived = 'OSEP',
    kOBEXSessionEventTypeGetCommandReceived = 'OSEG',
    kOBEXSessionEventTypeSetPathCommandReceived = 'OSES',
    kOBEXSessionEventTypeAbortCommandReceived = 'OSEA',
    kOBEXSessionEventTypeError = 'OGEE'
};
typedef uint32_t OBEXSessionEventType;
struct OBEXSessionEvent;
typedef struct OBEXSessionEvent OBEXSessionEvent;

struct OBEXSessionEvent {
    OBEXSessionEventType type;
    OBEXSessionRef session;
    void *refCon;
    Boolean isEndOfEventData;
    void *reserved1;
    void *reserved2;
    union {
        OBEXConnectCommandResponseData connectCommandResponseData;
        OBEXDisconnectCommandResponseData disconnectCommandResponseData;
        OBEXPutCommandResponseData putCommandResponseData;
        OBEXGetCommandResponseData getCommandResponseData;
        OBEXSetPathCommandResponseData setPathCommandResponseData;
        OBEXAbortCommandResponseData abortCommandResponseData;
        OBEXConnectCommandData connectCommandData;
        OBEXDisconnectCommandData disconnectCommandData;
        OBEXPutCommandData putCommandData;
        OBEXGetCommandData getCommandData;
        OBEXSetPathCommandData setPathCommandData;
        OBEXAbortCommandData abortCommandData;
        OBEXErrorData errorData;
    } u;
};
typedef void (*OBEXSessionEventCallback)(const OBEXSessionEvent *) API_UNAVAILABLE(ios, watchos, tvos);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionDelete(OBEXSessionRef inSessionRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionHasOpenOBEXConnection(OBEXSessionRef inSessionRef, Boolean *outIsConnected) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionGetMaxPacketLength(OBEXSessionRef inSessionRef, OBEXMaxPacketLength *outLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionGetAvailableCommandPayloadLength(OBEXSessionRef inSessionRef, OBEXOpCode inOpCode, OBEXMaxPacketLength *outLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionGetAvailableCommandResponsePayloadLength(OBEXSessionRef inSessionRef, OBEXOpCode inOpCode, OBEXMaxPacketLength *outLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionConnect(OBEXSessionRef inSessionRef, OBEXFlags inFlags, OBEXMaxPacketLength inMaxPacketLength, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionDisconnect(OBEXSessionRef inSessionRef, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionPut(OBEXSessionRef inSessionRef, Boolean inIsFinalChunk, void *inHeadersData, size_t inHeadersDataLength, void *inBodyData, size_t inBodyDataLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionGet(OBEXSessionRef inSessionRef, Boolean inIsFinalChunk, void *inHeadersData, size_t inHeadersDataLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionAbort(OBEXSessionRef inSessionRef, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionSetPath(OBEXSessionRef inSessionRef, OBEXFlags inFlags, OBEXConstants inConstants, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionConnectResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, OBEXFlags inFlags, OBEXMaxPacketLength inMaxPacketLength, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionDisconnectResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionGetResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionPutResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionAbortResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionSetPathResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionSetServerCallback(OBEXSessionRef inSessionRef, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#define kCharsetStringISO88591 "CHARSET=ISO-8859-1"
#define kCharsetStringUTF8 "UTF-8"
#define kEncodingStringQuotedPrintable "QUOTED-PRINTABLE"
#define kEncodingStringBase64 "BASE-64"
#define kEncodingString8Bit "8BIT"

API_UNAVAILABLE(ios, watchos, tvos) CFDataRef OBEXCreateVCard(const void *inFirstName, uint32_t inFirstNameLength, const void *inLastName, uint32_t inLastNameLength, const void *inFriendlyName, uint32_t inFriendlyNameLength, const void *inNameCharset, uint32_t inNameCharsetLength, const void *inHomePhone, uint32_t inHomePhoneLength, const void *inWorkPhone, uint32_t inWorkPhoneLength, const void *inCellPhone, uint32_t inCellPhoneLength, const void *inFaxPhone, uint32_t inFaxPhoneLength, const void *inEMailAddress, uint32_t inEMailAddressLength, const void *inEMailAddressCharset, uint32_t inEMailAddressCharsetLength, const void *inOrganization, uint32_t inOrganizationLength, const void *inOrganizationCharset, uint32_t inOrganizationCharsetLength, const void *inTitle, uint32_t inTitleLength, const void *inTitleCharset, uint32_t inTitleCharsetLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) CFDataRef OBEXCreateVEvent(const char *inCharset, uint32_t inCharsetLength, const char *inEncoding, uint32_t inEncodingLength, const char *inEventStartDate, uint32_t inEventStartDateLength, const char *inEventEndDate, uint32_t inEventEndDateLength, const char *inAlarmDate, uint32_t inAlarmDateLength, const char *inCategory, uint32_t inCategoryLength, const char *inSummary, uint32_t inSummaryLength, const char *inLocation, uint32_t inLocationLength, const char *inXIRMCLUID, uint32_t inXIRMCLUIDLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern CFStringRef kOBEXHeaderIDKeyName;
extern CFStringRef kOBEXHeaderIDKeyType;
extern CFStringRef kOBEXHeaderIDKeyDescription;
extern CFStringRef kOBEXHeaderIDKeyTimeISO;
extern CFStringRef kOBEXHeaderIDKeyTime4Byte;
extern CFStringRef kOBEXHeaderIDKeyTarget;
extern CFStringRef kOBEXHeaderIDKeyHTTP;
extern CFStringRef kOBEXHeaderIDKeyBody;
extern CFStringRef kOBEXHeaderIDKeyEndOfBody;
extern CFStringRef kOBEXHeaderIDKeyWho;
extern CFStringRef kOBEXHeaderIDKeyAppParameters;
extern CFStringRef kOBEXHeaderIDKeyAuthorizationChallenge;
extern CFStringRef kOBEXHeaderIDKeyAuthorizationResponse;
extern CFStringRef kOBEXHeaderIDKeyObjectClass;
extern CFStringRef kOBEXHeaderIDKeyCount;
extern CFStringRef kOBEXHeaderIDKeyLength;
extern CFStringRef kOBEXHeaderIDKeyConnectionID;
extern CFStringRef kOBEXHeaderIDKeyByteSequence;
extern CFStringRef kOBEXHeaderIDKeyUnknownUnicodeText;
extern CFStringRef kOBEXHeaderIDKeyUnknownByteSequence;
extern CFStringRef kOBEXHeaderIDKeyUnknown1ByteQuantity;
extern CFStringRef kOBEXHeaderIDKeyUnknown4ByteQuantity;
extern CFStringRef kOBEXHeaderIDKeyUserDefined;
API_UNAVAILABLE(ios, watchos, tvos) CFDictionaryRef OBEXGetHeaders(const void *inData, size_t inDataSize) __attribute__((cf_returns_retained));
API_UNAVAILABLE(ios, watchos, tvos) CFMutableDataRef OBEXHeadersToBytes(CFDictionaryRef dictionaryOfHeaders);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddNameHeader(CFStringRef name, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddDescriptionHeader(CFStringRef description, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddCountHeader(uint32_t count, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddTime4ByteHeader(uint32_t time4Byte, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddLengthHeader(uint32_t length, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddTypeHeader(CFStringRef type, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddTimeISOHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddTargetHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddHTTPHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddBodyHeader(const void *inHeaderData, uint32_t inHeaderDataLength, Boolean isEndOfBody, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddWhoHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddConnectionIDHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddApplicationParameterHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddByteSequenceHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddObjectClassHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddAuthorizationChallengeHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddAuthorizationResponseHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddUserDefinedHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);

#ifdef __cplusplus
}
#endif
