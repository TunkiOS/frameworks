#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/ContactsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const CNErrorDomain API_AVAILABLE(macos(10.11));
enum __attribute__((enum_extensibility(open))) CNErrorCode : NSInteger;
typedef enum CNErrorCode CNErrorCode;

enum __attribute__((ns_error_domain(CNErrorDomain))) API_AVAILABLE(macos(10.11)) CNErrorCode : NSInteger {
    CNErrorCodeCommunicationError = 1,
    CNErrorCodeDataAccessError = 2,
    CNErrorCodeAuthorizationDenied = 100,
    CNErrorCodeNoAccessableWritableContainers API_AVAILABLE(macos(10.13.3)) = 101,
    CNErrorCodeUnauthorizedKeys API_AVAILABLE(macos(10.14), ios(13.0), watchos(6.0)) = 102,
    CNErrorCodeFeatureDisabledByUser API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0)) = 103,
    CNErrorCodeFeatureNotAvailable API_AVAILABLE(macos(14), ios(17), watchos(10)) = 104,
    CNErrorCodeRecordDoesNotExist = 200,
    CNErrorCodeInsertedRecordAlreadyExists = 201,
    CNErrorCodeContainmentCycle = 202,
    CNErrorCodeContainmentScope = 203,
    CNErrorCodeParentRecordDoesNotExist = 204,
    CNErrorCodeRecordIdentifierInvalid = 205,
    CNErrorCodeRecordNotWritable API_AVAILABLE(macos(10.14), ios(13.0), watchos(6.0)) = 206,
    CNErrorCodeParentContainerNotWritable API_AVAILABLE(macos(10.14), ios(13.0), watchos(6.0)) = 207,
    CNErrorCodeValidationMultipleErrors = 300,
    CNErrorCodeValidationTypeMismatch = 301,
    CNErrorCodeValidationConfigurationError = 302,
    CNErrorCodePredicateInvalid = 400,
    CNErrorCodePolicyViolation = 500,
    CNErrorCodeClientIdentifierInvalid = 600,
    CNErrorCodeClientIdentifierDoesNotExist = 601,
    CNErrorCodeClientIdentifierCollision = 602,
    CNErrorCodeChangeHistoryExpired = 603,
    CNErrorCodeChangeHistoryInvalidAnchor = 604,
    CNErrorCodeChangeHistoryInvalidFetchRequest = 605,
    CNErrorCodeVCardMalformed API_AVAILABLE(macos(10.13)) = 700,
    CNErrorCodeVCardSummarizationError API_AVAILABLE(macos(10.14)) = 701
};
__attribute__((visibility("default"))) extern NSString *const CNErrorUserInfoAffectedRecordsKey API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0));
__attribute__((visibility("default"))) extern NSString *const CNErrorUserInfoAffectedRecordIdentifiersKey API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0));
__attribute__((visibility("default"))) extern NSString *const CNErrorUserInfoValidationErrorsKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNErrorUserInfoKeyPathsKey API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0));

#ifdef __cplusplus
}
#endif
