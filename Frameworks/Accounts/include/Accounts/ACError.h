#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Accounts/AccountsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const ACErrorDomain API_AVAILABLE(ios(5.0), macos(10.8));

enum ACErrorCode {
    ACErrorUnknown = 1,
    ACErrorAccountMissingRequiredProperty = 2,
    ACErrorAccountAuthenticationFailed = 3,
    ACErrorAccountTypeInvalid = 4,
    ACErrorAccountAlreadyExists = 5,
    ACErrorAccountNotFound = 6,
    ACErrorPermissionDenied = 7,
    ACErrorAccessInfoInvalid = 8,
    ACErrorClientPermissionDenied = 9,
    ACErrorAccessDeniedByProtectionPolicy = 10,
    ACErrorCredentialNotFound = 11,
    ACErrorFetchCredentialFailed = 12,
    ACErrorStoreCredentialFailed = 13,
    ACErrorRemoveCredentialFailed = 14,
    ACErrorUpdatingNonexistentAccount = 15,
    ACErrorInvalidClientBundleID = 16,
    ACErrorDeniedByPlugin = 17,
    ACErrorCoreDataSaveFailed = 18,
    ACErrorFailedSerializingAccountInfo = 19,
    ACErrorInvalidCommand = 20,
    ACErrorMissingTransportMessageID = 21,
    ACErrorCredentialItemNotFound = 22,
    ACErrorCredentialItemNotExpired = 23
};
typedef enum ACErrorCode ACErrorCode;

#ifdef __cplusplus
}
#endif
