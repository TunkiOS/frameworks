#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) extern NSString *const _Nonnull CKErrorDomain;
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) extern NSString *const _Nonnull CKPartialErrorsByItemIDKey;
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) extern NSString *const _Nonnull CKRecordChangedErrorAncestorRecordKey;
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) extern NSString *const _Nonnull CKRecordChangedErrorServerRecordKey;
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) extern NSString *const _Nonnull CKRecordChangedErrorClientRecordKey;
__attribute__((visibility("default"))) extern NSString *const _Nonnull CKErrorUserDidResetEncryptedDataKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) extern NSString *const _Nonnull CKErrorRetryAfterKey;
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKErrorCode : NSInteger;
typedef enum CKErrorCode CKErrorCode API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0));

enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKErrorCode : NSInteger {
    CKErrorInternalError API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 1,
    CKErrorPartialFailure API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 2,
    CKErrorNetworkUnavailable API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 3,
    CKErrorNetworkFailure API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 4,
    CKErrorBadContainer API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 5,
    CKErrorServiceUnavailable API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 6,
    CKErrorRequestRateLimited API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 7,
    CKErrorMissingEntitlement API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 8,
    CKErrorNotAuthenticated API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 9,
    CKErrorPermissionFailure API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 10,
    CKErrorUnknownItem API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 11,
    CKErrorInvalidArguments API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 12,
    CKErrorResultsTruncated API_DEPRECATED("No longer supported.", macos(10.10, 10.12), ios(8.0, 10.0), tvos(9.0, 10.0), watchos(3.0, 3.0)) = 13,
    CKErrorServerRecordChanged API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 14,
    CKErrorServerRejectedRequest API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 15,
    CKErrorAssetFileNotFound API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 16,
    CKErrorAssetFileModified API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 17,
    CKErrorIncompatibleVersion API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 18,
    CKErrorConstraintViolation API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 19,
    CKErrorOperationCancelled API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 20,
    CKErrorChangeTokenExpired API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 21,
    CKErrorBatchRequestFailed API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 22,
    CKErrorZoneBusy API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 23,
    CKErrorBadDatabase API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 24,
    CKErrorQuotaExceeded API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 25,
    CKErrorZoneNotFound API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 26,
    CKErrorLimitExceeded API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 27,
    CKErrorUserDeletedZone API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) = 28,
    CKErrorTooManyParticipants API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 29,
    CKErrorAlreadyShared API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 30,
    CKErrorReferenceViolation API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 31,
    CKErrorManagedAccountRestricted API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 32,
    CKErrorParticipantMayNeedVerification API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) = 33,
    CKErrorServerResponseLost API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 34,
    CKErrorAssetNotAvailable API_AVAILABLE(macos(10.13), ios(11.3), tvos(11.3), watchos(4.3)) = 35,
    CKErrorAccountTemporarilyUnavailable API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) = 36,
    CKErrorParticipantAlreadyInvited API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) = 37
};

#ifdef __cplusplus
}
#endif
