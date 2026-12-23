#pragma once
#include <os/availability.h>
#include <stdio.h>
#include <stdint.h>
#include <CoreServices/CoreServices.h>
#include <IOBluetooth/IOBluetoothUserLib.h>

/// What went wrong, or 0.
typedef int32_t OBEXError;

#ifdef __cplusplus
extern "C" {
#endif

/// What can go wrong.
enum OBEXErrorCodes {
    /// The lowest error number.
    kOBEXErrorRangeMin = -21850,
    /// The highest error number.
    kOBEXErrorRangeMax = -21899,
    /// Nothing went wrong.
    kOBEXSuccess = 0,
    /// What went wrong: general.
    kOBEXGeneralError = -21850,
    /// What went wrong: no resources.
    kOBEXNoResourcesError = -21851,
    /// What went wrong: unsupported.
    kOBEXUnsupportedError = -21852,
    /// What went wrong: internal.
    kOBEXInternalError = -21853,
    /// What went wrong: bad argument.
    kOBEXBadArgumentError = -21854,
    /// What went wrong: timeout.
    kOBEXTimeoutError = -21855,
    /// What went wrong: bad request.
    kOBEXBadRequestError = -21856,
    /// What went wrong: cancelled.
    kOBEXCancelledError = -21857,
    /// What went wrong: forbidden.
    kOBEXForbiddenError = -21858,
    /// What went wrong: unauthorized.
    kOBEXUnauthorizedError = -21859,
    /// What went wrong: not acceptable.
    kOBEXNotAcceptableError = -21860,
    /// What went wrong: conflict.
    kOBEXConflictError = -21861,
    /// What went wrong: method not allowed.
    kOBEXMethodNotAllowedError = -21862,
    /// What went wrong: not found.
    kOBEXNotFoundError = -21863,
    /// What went wrong: not implemented.
    kOBEXNotImplementedError = -21864,
    /// What went wrong: precondition failed.
    kOBEXPreconditionFailedError = -21865,
    /// What went wrong: session busy.
    kOBEXSessionBusyError = -21875,
    /// What went wrong: session not connected.
    kOBEXSessionNotConnectedError = -21876,
    /// What went wrong: session bad request.
    kOBEXSessionBadRequestError = -21877,
    /// What went wrong: session bad response.
    kOBEXSessionBadResponseError = -21878,
    /// What went wrong: session no transport.
    kOBEXSessionNoTransportError = -21879,
    /// What went wrong: session transport died.
    kOBEXSessionTransportDiedError = -21880,
    /// What went wrong: session timeout.
    kOBEXSessionTimeoutError = -21881,
    /// What went wrong: session already connected.
    kOBEXSessionAlreadyConnectedError = -21882
};

/// The numbers of the headers.
enum OBEXHeaderIdentifiers {
    /// The number of the header name.
    kOBEXHeaderIDName = 1,
    /// The number of the header description.
    kOBEXHeaderIDDescription = 5,
    /// The number of the header reserved range start.
    kOBEXHeaderIDReservedRangeStart = 16,
    /// The number of the header reserved range end.
    kOBEXHeaderIDReservedRangeEnd = 47,
    /// The number of the header user defined range start.
    kOBEXHeaderIDUserDefinedRangeStart = 48,
    /// The number of the header user defined range end.
    kOBEXHeaderIDUserDefinedRangeEnd = 63,
    /// The number of the header type.
    kOBEXHeaderIDType = 66,
    /// The number of the header time ISO.
    kOBEXHeaderIDTimeISO = 68,
    /// The number of the header target.
    kOBEXHeaderIDTarget = 70,
    /// The number of the header HTTP.
    kOBEXHeaderIDHTTP = 71,
    /// The number of the header body.
    kOBEXHeaderIDBody = 72,
    /// The number of the header end of body.
    kOBEXHeaderIDEndOfBody = 73,
    /// The number of the header who.
    kOBEXHeaderIDWho = 74,
    /// The number of the header app parameters.
    kOBEXHeaderIDAppParameters = 76,
    /// The number of the header authorization challenge.
    kOBEXHeaderIDAuthorizationChallenge = 77,
    /// The number of the header authorization response.
    kOBEXHeaderIDAuthorizationResponse = 78,
    /// The number of the header object class.
    kOBEXHeaderIDObjectClass = 79,
    /// The number of the header count.
    kOBEXHeaderIDCount = 192,
    /// The number of the header length.
    kOBEXHeaderIDLength = 195,
    /// The number of the header time4 byte.
    kOBEXHeaderIDTime4Byte = 196,
    /// The number of the header connection ID.
    kOBEXHeaderIDConnectionID = 203,
    /// The number of the header OBEX13 WANUUID.
    kOBEXHeaderIDOBEX13WANUUID = 80,
    /// The number of the header OBEX13 object class.
    kOBEXHeaderIDOBEX13ObjectClass = 81,
    /// The number of the header OBEX13 session parameters.
    kOBEXHeaderIDOBEX13SessionParameters = 82,
    /// The number of the header OBEX13 session sequence number.
    kOBEXHeaderIDOBEX13SessionSequenceNumber = 147,
    /// The number of the header OBEX13 creator ID.
    kOBEXHeaderIDOBEX13CreatorID = 207
};

/// The answers there are.
enum OBEXOpCodeResponseValues {
    /// The answer "reserved range start".
    kOBEXResponseCodeReservedRangeStart = 0,
    /// The answer "reserved range end".
    kOBEXResponseCodeReservedRangeEnd = 15,
    /// The answer "continue".
    kOBEXResponseCodeContinue = 16,
    /// The answer "continue", with the bit for the last packet.
    kOBEXResponseCodeContinueWithFinalBit = 144,
    /// The answer "success".
    kOBEXResponseCodeSuccess = 32,
    /// The answer "success", with the bit for the last packet.
    kOBEXResponseCodeSuccessWithFinalBit = 160,
    /// The answer "created".
    kOBEXResponseCodeCreated = 33,
    /// The answer "created", with the bit for the last packet.
    kOBEXResponseCodeCreatedWithFinalBit = 161,
    /// The answer "accepted".
    kOBEXResponseCodeAccepted = 34,
    /// The answer "accepted", with the bit for the last packet.
    kOBEXResponseCodeAcceptedWithFinalBit = 162,
    /// The answer "non authoritative info".
    kOBEXResponseCodeNonAuthoritativeInfo = 35,
    /// The answer "non authoritative info", with the bit for the last packet.
    kOBEXResponseCodeNonAuthoritativeInfoWithFinalBit = 163,
    /// The answer "no content".
    kOBEXResponseCodeNoContent = 36,
    /// The answer "no content", with the bit for the last packet.
    kOBEXResponseCodeNoContentWithFinalBit = 164,
    /// The answer "reset content".
    kOBEXResponseCodeResetContent = 37,
    /// The answer "reset content", with the bit for the last packet.
    kOBEXResponseCodeResetContentWithFinalBit = 165,
    /// The answer "partial content".
    kOBEXResponseCodePartialContent = 38,
    /// The answer "partial content", with the bit for the last packet.
    kOBEXResponseCodePartialContentWithFinalBit = 166,
    /// The answer "multiple choices".
    kOBEXResponseCodeMultipleChoices = 48,
    /// The answer "multiple choices", with the bit for the last packet.
    kOBEXResponseCodeMultipleChoicesWithFinalBit = 176,
    /// The answer "moved permanently".
    kOBEXResponseCodeMovedPermanently = 49,
    /// The answer "moved permanently", with the bit for the last packet.
    kOBEXResponseCodeMovedPermanentlyWithFinalBit = 177,
    /// The answer "moved temporarily".
    kOBEXResponseCodeMovedTemporarily = 50,
    /// The answer "moved temporarily", with the bit for the last packet.
    kOBEXResponseCodeMovedTemporarilyWithFinalBit = 178,
    /// The answer "see other".
    kOBEXResponseCodeSeeOther = 51,
    /// The answer "see other", with the bit for the last packet.
    kOBEXResponseCodeSeeOtherWithFinalBit = 179,
    /// The answer "not modified".
    kOBEXResponseCodeNotModified = 52,
    /// The answer "not modified", with the bit for the last packet.
    kOBEXResponseCodeNotModifiedWithFinalBit = 180,
    /// The answer "use proxy".
    kOBEXResponseCodeUseProxy = 53,
    /// The answer "use proxy", with the bit for the last packet.
    kOBEXResponseCodeUseProxyWithFinalBit = 181,
    /// The answer "bad request".
    kOBEXResponseCodeBadRequest = 64,
    /// The answer "bad request", with the bit for the last packet.
    kOBEXResponseCodeBadRequestWithFinalBit = 192,
    /// The answer "unauthorized".
    kOBEXResponseCodeUnauthorized = 65,
    /// The answer "unauthorized", with the bit for the last packet.
    kOBEXResponseCodeUnauthorizedWithFinalBit = 193,
    /// The answer "payment required".
    kOBEXResponseCodePaymentRequired = 66,
    /// The answer "payment required", with the bit for the last packet.
    kOBEXResponseCodePaymentRequiredWithFinalBit = 194,
    /// The answer "forbidden".
    kOBEXResponseCodeForbidden = 67,
    /// The answer "forbidden", with the bit for the last packet.
    kOBEXResponseCodeForbiddenWithFinalBit = 195,
    /// The answer "not found".
    kOBEXResponseCodeNotFound = 68,
    /// The answer "not found", with the bit for the last packet.
    kOBEXResponseCodeNotFoundWithFinalBit = 196,
    /// The answer "method not allowed".
    kOBEXResponseCodeMethodNotAllowed = 69,
    /// The answer "method not allowed", with the bit for the last packet.
    kOBEXResponseCodeMethodNotAllowedWithFinalBit = 197,
    /// The answer "not acceptable".
    kOBEXResponseCodeNotAcceptable = 70,
    /// The answer "not acceptable", with the bit for the last packet.
    kOBEXResponseCodeNotAcceptableWithFinalBit = 198,
    /// The answer "proxy authentication required".
    kOBEXResponseCodeProxyAuthenticationRequired = 71,
    /// The answer "proxy authentication required", with the bit for the last packet.
    kOBEXResponseCodeProxyAuthenticationRequiredWithFinalBit = 199,
    /// The answer "request time out".
    kOBEXResponseCodeRequestTimeOut = 72,
    /// The answer "request time out", with the bit for the last packet.
    kOBEXResponseCodeRequestTimeOutWithFinalBit = 200,
    /// The answer "conflict".
    kOBEXResponseCodeConflict = 73,
    /// The answer "conflict", with the bit for the last packet.
    kOBEXResponseCodeConflictWithFinalBit = 201,
    /// The answer "gone".
    kOBEXResponseCodeGone = 74,
    /// The answer "gone", with the bit for the last packet.
    kOBEXResponseCodeGoneWithFinalBit = 202,
    /// The answer "length required".
    kOBEXResponseCodeLengthRequired = 75,
    /// The answer "length required final bit".
    kOBEXResponseCodeLengthRequiredFinalBit = 203,
    /// The answer "precondition failed".
    kOBEXResponseCodePreconditionFailed = 76,
    /// The answer "precondition failed", with the bit for the last packet.
    kOBEXResponseCodePreconditionFailedWithFinalBit = 204,
    /// The answer "requested entity too large".
    kOBEXResponseCodeRequestedEntityTooLarge = 77,
    /// The answer "requested entity too large", with the bit for the last packet.
    kOBEXResponseCodeRequestedEntityTooLargeWithFinalBit = 205,
    /// The answer "request URL too large".
    kOBEXResponseCodeRequestURLTooLarge = 78,
    /// The answer "request URL too large", with the bit for the last packet.
    kOBEXResponseCodeRequestURLTooLargeWithFinalBit = 206,
    /// The answer "unsupported media type".
    kOBEXResponseCodeUnsupportedMediaType = 79,
    /// The answer "unsupported media type", with the bit for the last packet.
    kOBEXResponseCodeUnsupportedMediaTypeWithFinalBit = 207,
    /// The answer "internal server error".
    kOBEXResponseCodeInternalServerError = 80,
    /// The answer "internal server error", with the bit for the last packet.
    kOBEXResponseCodeInternalServerErrorWithFinalBit = 208,
    /// The answer "not implemented".
    kOBEXResponseCodeNotImplemented = 81,
    /// The answer "not implemented", with the bit for the last packet.
    kOBEXResponseCodeNotImplementedWithFinalBit = 209,
    /// The answer "bad gateway".
    kOBEXResponseCodeBadGateway = 82,
    /// The answer "bad gateway", with the bit for the last packet.
    kOBEXResponseCodeBadGatewayWithFinalBit = 210,
    /// The answer "service unavailable".
    kOBEXResponseCodeServiceUnavailable = 83,
    /// The answer "service unavailable", with the bit for the last packet.
    kOBEXResponseCodeServiceUnavailableWithFinalBit = 211,
    /// The answer "gateway timeout".
    kOBEXResponseCodeGatewayTimeout = 84,
    /// The answer "gateway timeout", with the bit for the last packet.
    kOBEXResponseCodeGatewayTimeoutWithFinalBit = 212,
    /// The answer "HTTP version not supported".
    kOBEXResponseCodeHTTPVersionNotSupported = 85,
    /// The answer "HTTP version not supported", with the bit for the last packet.
    kOBEXResponseCodeHTTPVersionNotSupportedWithFinalBit = 213,
    /// The answer "database full".
    kOBEXResponseCodeDatabaseFull = 96,
    /// The answer "database full", with the bit for the last packet.
    kOBEXResponseCodeDatabaseFullWithFinalBit = 224,
    /// The answer "database locked".
    kOBEXResponseCodeDatabaseLocked = 97,
    /// The answer "database locked", with the bit for the last packet.
    kOBEXResponseCodeDatabaseLockedWithFinalBit = 225
};

/// The commands there are.
enum OBEXOpCodeCommandValues {
    /// The number of the command reserved.
    kOBEXOpCodeReserved = 4,
    /// The number of the command connect.
    kOBEXOpCodeConnect = 128,
    /// The number of the command disconnect.
    kOBEXOpCodeDisconnect = 129,
    /// The number of the command put.
    kOBEXOpCodePut = 2,
    /// The number of the command put with high bit set.
    kOBEXOpCodePutWithHighBitSet = 130,
    /// The number of the command get.
    kOBEXOpCodeGet = 3,
    /// The number of the command get with high bit set.
    kOBEXOpCodeGetWithHighBitSet = 131,
    /// The number of the command reserved with high bit set.
    kOBEXOpCodeReservedWithHighBitSet = 132,
    /// The number of the command set path.
    kOBEXOpCodeSetPath = 133,
    /// The number of the command abort.
    kOBEXOpCodeAbort = 255,
    /// The number of the command reserved range start.
    kOBEXOpCodeReservedRangeStart = 6,
    /// The number of the command reserved range end.
    kOBEXOpCodeReservedRangeEnd = 15,
    /// The number of the command user defined start.
    kOBEXOpCodeUserDefinedStart = 16,
    /// The number of the command user defined end.
    kOBEXOpCodeUserDefinedEnd = 31
};

/// The flags for connect.
enum OBEXConnectFlagValues {
    /// A flag: none.
    kOBEXConnectFlagNone = (0 << 0L),
    /// A flag: support multiple it LMP connections.
    kOBEXConnectFlagSupportMultipleItLMPConnections = (1 << 0L),
    /// Not used.
    kOBEXConnectFlag1Reserved = (1 << 1L),
    /// Not used.
    kOBEXConnectFlag2Reserved = (1 << 2L),
    /// Not used.
    kOBEXConnectFlag3Reserved = (1 << 3L),
    /// Not used.
    kOBEXConnectFlag4Reserved = (1 << 4L),
    /// Not used.
    kOBEXConnectFlag5Reserved = (1 << 5L),
    /// Not used.
    kOBEXConnectFlag6Reserved = (1 << 6L),
    /// Not used.
    kOBEXConnectFlag7Reserved = (1 << 7L)
};

/// The flags for put.
enum OBEXPutFlagValues {
    /// A flag: none.
    kOBEXPutFlagNone = (0 << 0L),
    /// A flag: go to parent dir first.
    kOBEXPutFlagGoToParentDirFirst = (1 << 0L),
    /// A flag: dont create directory.
    kOBEXPutFlagDontCreateDirectory = (1 << 1L),
    /// Not used.
    kOBEXPutFlag2Reserved = (1 << 2L),
    /// Not used.
    kOBEXPutFlag3Reserved = (1 << 3L),
    /// Not used.
    kOBEXPutFlag4Reserved = (1 << 4L),
    /// Not used.
    kOBEXPutFlag5Reserved = (1 << 5L),
    /// Not used.
    kOBEXPutFlag6Reserved = (1 << 6L),
    /// Not used.
    kOBEXPutFlag7Reserved = (1 << 7L)
};

/// The flags for nonce.
enum OBEXNonceFlagValues {
    /// A flag: none.
    kOBEXNonceFlagNone = (0 << 0L),
    /// A flag: send user ID in response.
    kOBEXNonceFlagSendUserIDInResponse = (1 << 0L),
    /// A flag: access mode read only.
    kOBEXNonceFlagAccessModeReadOnly = (1 << 1L),
    /// Not used.
    kOBEXNonceFlag2Reserved = (1 << 2L),
    /// Not used.
    kOBEXNonceFlag3Reserved = (1 << 3L),
    /// Not used.
    kOBEXNonceFlag4Reserved = (1 << 4L),
    /// Not used.
    kOBEXNonceFlag5Reserved = (1 << 5L),
    /// Not used.
    kOBEXNonceFlag6Reserved = (1 << 6L),
    /// Not used.
    kOBEXNonceFlag7Reserved = (1 << 7L)
};

/// How the name of what asks for a password can be coded.
enum OBEXRealmValues {
    /// A name coded in ASCII.
    kOBEXRealmASCII = 0,
    /// A name coded in ISO88591.
    kOBEXRealmISO88591 = 1,
    /// A name coded in ISO88592.
    kOBEXRealmISO88592 = 2,
    /// A name coded in ISO88593.
    kOBEXRealmISO88593 = 3,
    /// A name coded in ISO88594.
    kOBEXRealmISO88594 = 4,
    /// A name coded in ISO88595.
    kOBEXRealmISO88595 = 5,
    /// A name coded in ISO88596.
    kOBEXRealmISO88596 = 6,
    /// A name coded in ISO88597.
    kOBEXRealmISO88597 = 7,
    /// A name coded in ISO88598.
    kOBEXRealmISO88598 = 8,
    /// A name coded in ISO88599.
    kOBEXRealmISO88599 = 9,
    /// A name coded in UNICODE.
    kOBEXRealmUNICODE = 255
};

/// The commands for sessions.
enum OBEXOpCodeSessionValues {
    /// The number of the command create session.
    kOBEXOpCodeCreateSession = 0,
    /// The number of the command close session.
    kOBEXOpCodeCloseSession = 1,
    /// The number of the command suspend session.
    kOBEXOpCodeSuspendSession = 2,
    /// The number of the command resume session.
    kOBEXOpCodeResumeSession = 3,
    /// The number of the command set timeout.
    kOBEXOpCodeSetTimeout = 4
};

/// The parameters of sessions.
enum OBEXSessionParameterTags {
    /// The number of a session's parameter: device address.
    kOBEXSessionParameterTagDeviceAddress = 0,
    /// The number of a session's parameter: nonce.
    kOBEXSessionParameterTagNonce = 1,
    /// The number of a session's parameter: session ID.
    kOBEXSessionParameterTagSessionID = 2,
    /// The number of a session's parameter: next sequence number.
    kOBEXSessionParameterTagNextSequenceNumber = 3,
    /// The number of a session's parameter: timeout.
    kOBEXSessionParameterTagTimeout = 4,
    /// The number of a session's parameter: session opcode.
    kOBEXSessionParameterTagSessionOpcode = 5
};

/// The versions there are.
enum OBEXVersions {
    /// Version 1.0.
    kOBEXVersion10 = 16
};
/// The number of a header.
typedef uint8_t OBEXHeaderIdentifier;
/// A version.
typedef uint8_t OBEXVersion;
/// Flags of a command.
typedef uint8_t OBEXFlags;
/// The number of a command or an answer.
typedef uint8_t OBEXOpCode;
/// Not used by the standard, and 0.
typedef uint8_t OBEXConstants;
/// How many bytes a packet can have.
typedef uint16_t OBEXMaxPacketLength;
struct OpaqueOBEXSessionRef;
/// A session, for C.
typedef struct OpaqueOBEXSessionRef *OBEXSessionRef;
struct OBEXConnectCommandResponseData;
typedef struct OBEXConnectCommandResponseData OBEXConnectCommandResponseData;

/// The answer to the connect command.
struct OBEXConnectCommandResponseData {
    /// What the server answered.
    OBEXOpCode serverResponseOpCode;
    /// The headers.
    void *headerDataPtr;
    /// How many bytes of headers there are.
    size_t headerDataLength;
    /// How many bytes a packet can have.
    OBEXMaxPacketLength maxPacketSize;
    /// The version.
    OBEXVersion version;
    /// Flags.
    OBEXFlags flags;
};
struct OBEXDisconnectCommandResponseData;
typedef struct OBEXDisconnectCommandResponseData OBEXDisconnectCommandResponseData;

/// The answer to the disconnect command.
struct OBEXDisconnectCommandResponseData {
    /// What the server answered.
    OBEXOpCode serverResponseOpCode;
    /// The headers.
    void *headerDataPtr;
    /// How many bytes of headers there are.
    size_t headerDataLength;
};
struct OBEXPutCommandResponseData;
typedef struct OBEXPutCommandResponseData OBEXPutCommandResponseData;

/// The answer to the put command.
struct OBEXPutCommandResponseData {
    /// What the server answered.
    OBEXOpCode serverResponseOpCode;
    /// The headers.
    void *headerDataPtr;
    /// How many bytes of headers there are.
    size_t headerDataLength;
};
struct OBEXGetCommandResponseData;
typedef struct OBEXGetCommandResponseData OBEXGetCommandResponseData;

/// The answer to the get command.
struct OBEXGetCommandResponseData {
    /// What the server answered.
    OBEXOpCode serverResponseOpCode;
    /// The headers.
    void *headerDataPtr;
    /// How many bytes of headers there are.
    size_t headerDataLength;
};
struct OBEXSetPathCommandResponseData;
typedef struct OBEXSetPathCommandResponseData OBEXSetPathCommandResponseData;

/// The answer to the set path command.
struct OBEXSetPathCommandResponseData {
    /// What the server answered.
    OBEXOpCode serverResponseOpCode;
    /// The headers.
    void *headerDataPtr;
    /// How many bytes of headers there are.
    size_t headerDataLength;
    /// Flags.
    OBEXFlags flags;
    /// Not used by the standard, and 0.
    OBEXConstants constants;
};
struct OBEXAbortCommandResponseData;
typedef struct OBEXAbortCommandResponseData OBEXAbortCommandResponseData;

/// The answer to the abort command.
struct OBEXAbortCommandResponseData {
    /// What the server answered.
    OBEXOpCode serverResponseOpCode;
    /// The headers.
    void *headerDataPtr;
    /// How many bytes of headers there are.
    size_t headerDataLength;
};
struct OBEXConnectCommandData;
typedef struct OBEXConnectCommandData OBEXConnectCommandData;

/// What came with the connect command.
struct OBEXConnectCommandData {
    /// The headers.
    void *headerDataPtr;
    /// How many bytes of headers there are.
    size_t headerDataLength;
    /// How many bytes a packet can have.
    OBEXMaxPacketLength maxPacketSize;
    /// The version.
    OBEXVersion version;
    /// Flags.
    OBEXFlags flags;
};
struct OBEXDisconnectCommandData;
typedef struct OBEXDisconnectCommandData OBEXDisconnectCommandData;

/// What came with the disconnect command.
struct OBEXDisconnectCommandData {
    /// The headers.
    void *headerDataPtr;
    /// How many bytes of headers there are.
    size_t headerDataLength;
};
struct OBEXPutCommandData;
typedef struct OBEXPutCommandData OBEXPutCommandData;

/// What came with the put command.
struct OBEXPutCommandData {
    /// The headers.
    void *headerDataPtr;
    /// How many bytes of headers there are.
    size_t headerDataLength;
    /// How many bytes are still to come.
    size_t bodyDataLeftToSend;
};
struct OBEXGetCommandData;
typedef struct OBEXGetCommandData OBEXGetCommandData;

/// What came with the get command.
struct OBEXGetCommandData {
    /// The headers.
    void *headerDataPtr;
    /// How many bytes of headers there are.
    size_t headerDataLength;
};
struct OBEXSetPathCommandData;
typedef struct OBEXSetPathCommandData OBEXSetPathCommandData;

/// What came with the set path command.
struct OBEXSetPathCommandData {
    /// The headers.
    void *headerDataPtr;
    /// How many bytes of headers there are.
    size_t headerDataLength;
    /// Flags.
    OBEXFlags flags;
    /// Not used by the standard, and 0.
    OBEXConstants constants;
};
struct OBEXAbortCommandData;
typedef struct OBEXAbortCommandData OBEXAbortCommandData;

/// What came with the abort command.
struct OBEXAbortCommandData {
    /// The headers.
    void *headerDataPtr;
    /// How many bytes of headers there are.
    size_t headerDataLength;
};
struct OBEXErrorData;
typedef struct OBEXErrorData OBEXErrorData;

/// What went wrong, and the data that came.
struct OBEXErrorData {
    /// What went wrong.
    OBEXError error;
    /// The bytes.
    void *dataPtr;
    /// How many bytes there are.
    size_t dataLength;
};

/// What can happen in a session.
enum OBEXSessionEventTypes {
    /// What happened: connect command response received.
    kOBEXSessionEventTypeConnectCommandResponseReceived = 'OCEC',
    /// What happened: disconnect command response received.
    kOBEXSessionEventTypeDisconnectCommandResponseReceived = 'OCED',
    /// What happened: put command response received.
    kOBEXSessionEventTypePutCommandResponseReceived = 'OCEP',
    /// What happened: get command response received.
    kOBEXSessionEventTypeGetCommandResponseReceived = 'OCEG',
    /// What happened: set path command response received.
    kOBEXSessionEventTypeSetPathCommandResponseReceived = 'OCES',
    /// What happened: abort command response received.
    kOBEXSessionEventTypeAbortCommandResponseReceived = 'OCEA',
    /// What happened: connect command received.
    kOBEXSessionEventTypeConnectCommandReceived = 'OSEC',
    /// What happened: disconnect command received.
    kOBEXSessionEventTypeDisconnectCommandReceived = 'OSED',
    /// What happened: put command received.
    kOBEXSessionEventTypePutCommandReceived = 'OSEP',
    /// What happened: get command received.
    kOBEXSessionEventTypeGetCommandReceived = 'OSEG',
    /// What happened: set path command received.
    kOBEXSessionEventTypeSetPathCommandReceived = 'OSES',
    /// What happened: abort command received.
    kOBEXSessionEventTypeAbortCommandReceived = 'OSEA',
    /// What happened: error.
    kOBEXSessionEventTypeError = 'OGEE'
};
/// What happened in a session.
typedef uint32_t OBEXSessionEventType;
struct OBEXSessionEvent;
typedef struct OBEXSessionEvent OBEXSessionEvent;

/// Something that has happened in a session.
struct OBEXSessionEvent {
    /// What kind it is.
    OBEXSessionEventType type;
    /// The session.
    OBEXSessionRef session;
    /// What the program gave.
    void *refCon;
    /// Whether this was the last of it.
    Boolean isEndOfEventData;
    /// Not used.
    void *reserved1;
    /// Not used.
    void *reserved2;
    union {
        /// The answer to the connect command.
        OBEXConnectCommandResponseData connectCommandResponseData;
        /// The answer to the disconnect command.
        OBEXDisconnectCommandResponseData disconnectCommandResponseData;
        /// The answer to the put command.
        OBEXPutCommandResponseData putCommandResponseData;
        /// The answer to the get command.
        OBEXGetCommandResponseData getCommandResponseData;
        /// The answer to the set path command.
        OBEXSetPathCommandResponseData setPathCommandResponseData;
        /// The answer to the abort command.
        OBEXAbortCommandResponseData abortCommandResponseData;
        /// The connect command.
        OBEXConnectCommandData connectCommandData;
        /// The disconnect command.
        OBEXDisconnectCommandData disconnectCommandData;
        /// The put command.
        OBEXPutCommandData putCommandData;
        /// The get command.
        OBEXGetCommandData getCommandData;
        /// The set path command.
        OBEXSetPathCommandData setPathCommandData;
        /// The abort command.
        OBEXAbortCommandData abortCommandData;
        /// What went wrong.
        OBEXErrorData errorData;
    /// What belongs to the kind of event.
    } u;
};
/// Called when something has happened in a session.
typedef void (*OBEXSessionEventCallback)(const OBEXSessionEvent *) API_UNAVAILABLE(ios, watchos, tvos);
/// Ends a session and gives it back.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionDelete(OBEXSessionRef inSessionRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Whether a session is connected.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionHasOpenOBEXConnection(OBEXSessionRef inSessionRef, Boolean *outIsConnected) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// How many bytes a packet can have.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionGetMaxPacketLength(OBEXSessionRef inSessionRef, OBEXMaxPacketLength *outLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// How many bytes fit into a command.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionGetAvailableCommandPayloadLength(OBEXSessionRef inSessionRef, OBEXOpCode inOpCode, OBEXMaxPacketLength *outLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// How many bytes fit into an answer.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionGetAvailableCommandResponsePayloadLength(OBEXSessionRef inSessionRef, OBEXOpCode inOpCode, OBEXMaxPacketLength *outLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Connects to the server.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionConnect(OBEXSessionRef inSessionRef, OBEXFlags inFlags, OBEXMaxPacketLength inMaxPacketLength, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Leaves the server.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionDisconnect(OBEXSessionRef inSessionRef, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Sends an object.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionPut(OBEXSessionRef inSessionRef, Boolean inIsFinalChunk, void *inHeadersData, size_t inHeadersDataLength, void *inBodyData, size_t inBodyDataLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Asks for an object.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionGet(OBEXSessionRef inSessionRef, Boolean inIsFinalChunk, void *inHeadersData, size_t inHeadersDataLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Breaks off what is going on.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionAbort(OBEXSessionRef inSessionRef, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Goes to another folder.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionSetPath(OBEXSessionRef inSessionRef, OBEXFlags inFlags, OBEXConstants inConstants, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Sends the answer to a connect command.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionConnectResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, OBEXFlags inFlags, OBEXMaxPacketLength inMaxPacketLength, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Sends the answer to a disconnect command.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionDisconnectResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Sends the answer to a get command.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionGetResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Sends the answer to a put command.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionPutResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Sends the answer to a abort command.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionAbortResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Sends the answer to a set path command.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionSetPathResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Says what to call when commands come.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXSessionSetServerCallback(OBEXSessionRef inSessionRef, OBEXSessionEventCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#define kCharsetStringISO88591 "CHARSET=ISO-8859-1"
#define kCharsetStringUTF8 "UTF-8"
#define kEncodingStringQuotedPrintable "QUOTED-PRINTABLE"
#define kEncodingStringBase64 "BASE-64"
#define kEncodingString8Bit "8BIT"

/// Makes a contact as a vCard.
API_UNAVAILABLE(ios, watchos, tvos) CFDataRef OBEXCreateVCard(const void *inFirstName, uint32_t inFirstNameLength, const void *inLastName, uint32_t inLastNameLength, const void *inFriendlyName, uint32_t inFriendlyNameLength, const void *inNameCharset, uint32_t inNameCharsetLength, const void *inHomePhone, uint32_t inHomePhoneLength, const void *inWorkPhone, uint32_t inWorkPhoneLength, const void *inCellPhone, uint32_t inCellPhoneLength, const void *inFaxPhone, uint32_t inFaxPhoneLength, const void *inEMailAddress, uint32_t inEMailAddressLength, const void *inEMailAddressCharset, uint32_t inEMailAddressCharsetLength, const void *inOrganization, uint32_t inOrganizationLength, const void *inOrganizationCharset, uint32_t inOrganizationCharsetLength, const void *inTitle, uint32_t inTitleLength, const void *inTitleCharset, uint32_t inTitleCharsetLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Makes an event as a vEvent.
API_UNAVAILABLE(ios, watchos, tvos) CFDataRef OBEXCreateVEvent(const char *inCharset, uint32_t inCharsetLength, const char *inEncoding, uint32_t inEncodingLength, const char *inEventStartDate, uint32_t inEventStartDateLength, const char *inEventEndDate, uint32_t inEventEndDateLength, const char *inAlarmDate, uint32_t inAlarmDateLength, const char *inCategory, uint32_t inCategoryLength, const char *inSummary, uint32_t inSummaryLength, const char *inLocation, uint32_t inLocationLength, const char *inXIRMCLUID, uint32_t inXIRMCLUIDLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// The key for the header name, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyName;
/// The key for the header type, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyType;
/// The key for the header description, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyDescription;
/// The key for the header time ISO, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyTimeISO;
/// The key for the header time4 byte, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyTime4Byte;
/// The key for the header target, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyTarget;
/// The key for the header HTTP, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyHTTP;
/// The key for the header body, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyBody;
/// The key for the header end of body, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyEndOfBody;
/// The key for the header who, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyWho;
/// The key for the header app parameters, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyAppParameters;
/// The key for the header authorization challenge, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyAuthorizationChallenge;
/// The key for the header authorization response, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyAuthorizationResponse;
/// The key for the header object class, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyObjectClass;
/// The key for the header count, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyCount;
/// The key for the header length, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyLength;
/// The key for the header connection ID, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyConnectionID;
/// The key for the header byte sequence, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyByteSequence;
/// The key for the header unknown unicode text, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyUnknownUnicodeText;
/// The key for the header unknown byte sequence, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyUnknownByteSequence;
/// The key for the header unknown1 byte quantity, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyUnknown1ByteQuantity;
/// The key for the header unknown4 byte quantity, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyUnknown4ByteQuantity;
/// The key for the header user defined, in a dictionary of headers.
extern CFStringRef kOBEXHeaderIDKeyUserDefined;
/// Reads headers into a dictionary.
API_UNAVAILABLE(ios, watchos, tvos) CFDictionaryRef OBEXGetHeaders(const void *inData, size_t inDataSize) __attribute__((cf_returns_retained));
/// Writes the headers of a dictionary.
API_UNAVAILABLE(ios, watchos, tvos) CFMutableDataRef OBEXHeadersToBytes(CFDictionaryRef dictionaryOfHeaders);
/// Adds the header name to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddNameHeader(CFStringRef name, CFMutableDictionaryRef dictRef);
/// Adds the header description to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddDescriptionHeader(CFStringRef description, CFMutableDictionaryRef dictRef);
/// Adds the header count to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddCountHeader(uint32_t count, CFMutableDictionaryRef dictRef);
/// Adds the header time4 byte to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddTime4ByteHeader(uint32_t time4Byte, CFMutableDictionaryRef dictRef);
/// Adds the header length to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddLengthHeader(uint32_t length, CFMutableDictionaryRef dictRef);
/// Adds the header type to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddTypeHeader(CFStringRef type, CFMutableDictionaryRef dictRef);
/// Adds the header time ISO to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddTimeISOHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
/// Adds the header target to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddTargetHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
/// Adds the header HTTP to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddHTTPHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
/// Adds the header body to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddBodyHeader(const void *inHeaderData, uint32_t inHeaderDataLength, Boolean isEndOfBody, CFMutableDictionaryRef dictRef);
/// Adds the header who to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddWhoHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
/// Adds the header connection ID to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddConnectionIDHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
/// Adds the header application parameter to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddApplicationParameterHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
/// Adds the header byte sequence to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddByteSequenceHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
/// Adds the header object class to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddObjectClassHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
/// Adds the header authorization challenge to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddAuthorizationChallengeHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
/// Adds the header authorization response to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddAuthorizationResponseHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);
/// Adds the header user defined to a dictionary of headers.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError OBEXAddUserDefinedHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef);

#ifdef __cplusplus
}
#endif
