#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/** The error domain of errors the framework itself reports. */
FOUNDATION_EXPORT NSErrorDomain const CBErrorDomain;

/** What went wrong with a Bluetooth request. */
typedef NS_ERROR_ENUM(CBErrorDomain, CBError) {
    /** The cause is not known. */
    CBErrorUnknown = 0,
    /** An argument was not acceptable. */
    CBErrorInvalidParameters = 1,
    /** An attribute handle was not valid; the cached attribute table is probably stale. */
    CBErrorInvalidHandle = 2,
    /** The peripheral is not connected. */
    CBErrorNotConnected = 3,
    /** The radio has no room for the request. */
    CBErrorOutOfSpace = 4,
    /** The request was cancelled before it finished. */
    CBErrorOperationCancelled = 5,
    /** The connection attempt took too long. */
    CBErrorConnectionTimeout = 6,
    /** The peripheral ended the connection. */
    CBErrorPeripheralDisconnected = 7,
    /** A UUID is reserved and may not be used here. */
    CBErrorUUIDNotAllowed = 8,
    /** The peripheral manager is already advertising. */
    CBErrorAlreadyAdvertising = 9,
    /** The connection could not be made. */
    CBErrorConnectionFailed = 10,
    /** The system cannot hold another connection. */
    CBErrorConnectionLimitReached = 11,
    /** The identifier names no device the system knows. */
    CBErrorUnknownDevice = 12,
    /** The platform cannot do what was asked. */
    CBErrorOperationNotSupported = 13,
    /** The peripheral deleted the pairing information this device holds. */
    CBErrorPeerRemovedPairingInformation = 14,
    /** The link could not be encrypted in time. */
    CBErrorEncryptionTimedOut = 15,
    /** The system holds as many paired low-energy devices as it can. */
    CBErrorTooManyLEPairedDevices = 16,
    /** The app used up its allowance of background notifications for a peripheral. */
    CBErrorLeGattExceededBackgroundNotificationLimit = 17,
    /** The app is close to its allowance of background notifications for a peripheral. */
    CBErrorLeGattNearBackgroundNotificationLimit = 18,
    /** A channel sounding session could not be configured. */
    CBErrorChannelSoundingConfigurationFailed = 19,
    /** A channel sounding procedure failed. */
    CBErrorChannelSoundingProcedureFailed = 20,
};

/** The error domain of errors that a remote device's attribute protocol reported. */
FOUNDATION_EXPORT NSErrorDomain const CBATTErrorDomain;

/** An attribute protocol result code, as the ATT specification numbers them. */
typedef NS_ERROR_ENUM(CBATTErrorDomain, CBATTError) {
    /** The request succeeded. */
    CBATTErrorSuccess = 0x00,
    /** The attribute handle does not exist. */
    CBATTErrorInvalidHandle = 0x01,
    /** The attribute may not be read. */
    CBATTErrorReadNotPermitted = 0x02,
    /** The attribute may not be written. */
    CBATTErrorWriteNotPermitted = 0x03,
    /** The request's PDU was malformed. */
    CBATTErrorInvalidPdu = 0x04,
    /** The link must be authenticated first. */
    CBATTErrorInsufficientAuthentication = 0x05,
    /** The server does not support the request. */
    CBATTErrorRequestNotSupported = 0x06,
    /** The offset is past the end of the attribute. */
    CBATTErrorInvalidOffset = 0x07,
    /** The client lacks authorization. */
    CBATTErrorInsufficientAuthorization = 0x08,
    /** The prepared-write queue is full. */
    CBATTErrorPrepareQueueFull = 0x09,
    /** No attribute was found in the range. */
    CBATTErrorAttributeNotFound = 0x0A,
    /** The attribute cannot be read with a blob request. */
    CBATTErrorAttributeNotLong = 0x0B,
    /** The encryption key is too short. */
    CBATTErrorInsufficientEncryptionKeySize = 0x0C,
    /** The value's length is wrong for the attribute. */
    CBATTErrorInvalidAttributeValueLength = 0x0D,
    /** An error with no more specific code occurred. */
    CBATTErrorUnlikelyError = 0x0E,
    /** The link must be encrypted first. */
    CBATTErrorInsufficientEncryption = 0x0F,
    /** The attribute type is not a supported grouping. */
    CBATTErrorUnsupportedGroupType = 0x10,
    /** The server lacks the resources to answer. */
    CBATTErrorInsufficientResources = 0x11,
};

NS_ASSUME_NONNULL_END
