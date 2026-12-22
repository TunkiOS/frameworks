#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of this framework's errors.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) extern NSString *const _Nonnull CKErrorDomain;
/// The errors of the single items, by their identifiers.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) extern NSString *const _Nonnull CKPartialErrorsByItemIDKey;
/// The record as it was before both changes.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) extern NSString *const _Nonnull CKRecordChangedErrorAncestorRecordKey;
/// The record as it is on the server.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) extern NSString *const _Nonnull CKRecordChangedErrorServerRecordKey;
/// The record that was to be saved.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) extern NSString *const _Nonnull CKRecordChangedErrorClientRecordKey;
/// Whether a zone is gone because the user has reset their encrypted data.
__attribute__((visibility("default"))) extern NSString *const _Nonnull CKErrorUserDidResetEncryptedDataKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
/// How many seconds to wait before trying again.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) extern NSString *const _Nonnull CKErrorRetryAfterKey;
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKErrorCode : NSInteger;
typedef enum CKErrorCode CKErrorCode API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0));

/// What went wrong.
enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKErrorCode : NSInteger {
    /// Something in the framework itself.
    CKErrorInternalError API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 1,
    /// Some items failed. The error has one for each.
    CKErrorPartialFailure API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 2,
    /// There is no network.
    CKErrorNetworkUnavailable API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 3,
    /// The network failed.
    CKErrorNetworkFailure API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 4,
    /// The container isn't one that the program can use.
    CKErrorBadContainer API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 5,
    /// The service can't be used now.
    CKErrorServiceUnavailable API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 6,
    /// The program asks too often.
    CKErrorRequestRateLimited API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 7,
    /// The program lacks an entitlement.
    CKErrorMissingEntitlement API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 8,
    /// The user isn't signed in.
    CKErrorNotAuthenticated API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 9,
    /// The user may not do this.
    CKErrorPermissionFailure API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 10,
    /// There is no such item.
    CKErrorUnknownItem API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 11,
    /// The request makes no sense.
    CKErrorInvalidArguments API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 12,
    /// There were too many results. This is no longer used.
    CKErrorResultsTruncated API_DEPRECATED("No longer supported.", macos(10.10, 10.12), ios(8.0, 10.0), tvos(9.0, 10.0), watchos(3.0, 3.0)) = 13,
    /// The server has a newer record.
    CKErrorServerRecordChanged API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 14,
    /// The server doesn't take the request.
    CKErrorServerRejectedRequest API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 15,
    /// The file of an asset isn't there.
    CKErrorAssetFileNotFound API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 16,
    /// The file of an asset was changed while it was sent.
    CKErrorAssetFileModified API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 17,
    /// The program is too old.
    CKErrorIncompatibleVersion API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 18,
    /// A field that must be unique isn't.
    CKErrorConstraintViolation API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 19,
    /// It was cancelled.
    CKErrorOperationCancelled API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 20,
    /// The token is too old. Everything has to be fetched again.
    CKErrorChangeTokenExpired API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 21,
    /// Another item failed, and all were to be saved or none.
    CKErrorBatchRequestFailed API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 22,
    /// The zone has too much to do.
    CKErrorZoneBusy API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 23,
    /// The database can't do this.
    CKErrorBadDatabase API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 24,
    /// There is no more room.
    CKErrorQuotaExceeded API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 25,
    /// There is no such zone.
    CKErrorZoneNotFound API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 26,
    /// The request is too large.
    CKErrorLimitExceeded API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 27,
    /// The user has deleted the zone in the settings.
    CKErrorUserDeletedZone API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 28,
    /// Too many people have joined.
    CKErrorTooManyParticipants API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 29,
    /// The record or one that it belongs to is shared already.
    CKErrorAlreadyShared API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 30,
    /// A record refers to one that isn't there.
    CKErrorReferenceViolation API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 31,
    /// The user's organization doesn't allow it.
    CKErrorManagedAccountRestricted API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 32,
    /// The user has to prove an address first.
    CKErrorParticipantMayNeedVerification API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 33,
    /// The answer didn't come. It may have been done or not.
    CKErrorServerResponseLost API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 34,
    /// The file of an asset can't be fetched.
    CKErrorAssetNotAvailable API_AVAILABLE(macos(10.13), ios(11.3), tvos(11.3), watchos(4.3)) = 35,
    /// The account can't be used now.
    CKErrorAccountTemporarilyUnavailable API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) = 36,
    /// The person was invited before.
    CKErrorParticipantAlreadyInvited API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) = 37
};

#ifdef __cplusplus
}
#endif
