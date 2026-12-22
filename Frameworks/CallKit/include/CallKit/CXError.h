#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull CXErrorDomain API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);
__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull CXErrorDomainIncomingCall API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);
__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull CXErrorDomainRequestTransaction API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);
__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull CXErrorDomainCallDirectoryManager API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);
__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull CXErrorDomainNotificationServiceExtension API_AVAILABLE(ios(14.5), macCatalyst(14.5), watchos(9.0)) API_UNAVAILABLE(tvos, macos);
enum CXErrorCode : NSInteger;
typedef enum CXErrorCode CXErrorCode;

enum __attribute__((ns_error_domain(CXErrorDomain))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXErrorCode : NSInteger {
    CXErrorCodeUnknownError = 0,
    CXErrorCodeUnentitled API_AVAILABLE(ios(13.2), macCatalyst(13.2), watchos(9.0)) API_UNAVAILABLE(macos) = 1,
    CXErrorCodeInvalidArgument API_AVAILABLE(ios(13.2), macCatalyst(13.2), watchos(9.0)) API_UNAVAILABLE(macos) = 2,
    CXErrorCodeMissingVoIPBackgroundMode API_AVAILABLE(ios(14.5), macCatalyst(14.5), watchos(9.0)) API_UNAVAILABLE(tvos, macos) = 3
};
enum CXErrorCodeIncomingCallError : NSInteger;
typedef enum CXErrorCodeIncomingCallError CXErrorCodeIncomingCallError;

enum __attribute__((ns_error_domain(CXErrorDomainIncomingCall))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXErrorCodeIncomingCallError : NSInteger {
    CXErrorCodeIncomingCallErrorUnknown = 0,
    CXErrorCodeIncomingCallErrorUnentitled = 1,
    CXErrorCodeIncomingCallErrorCallUUIDAlreadyExists = 2,
    CXErrorCodeIncomingCallErrorFilteredByDoNotDisturb = 3,
    CXErrorCodeIncomingCallErrorFilteredByBlockList = 4,
    CXErrorCodeIncomingCallErrorFilteredDuringRestrictedSharingMode = 5,
    CXErrorCodeIncomingCallErrorCallIsProtected = 6,
    CXErrorCodeIncomingCallErrorFilteredBySensitiveParticipants = 7
};
enum CXErrorCodeRequestTransactionError : NSInteger;
typedef enum CXErrorCodeRequestTransactionError CXErrorCodeRequestTransactionError;

enum __attribute__((ns_error_domain(CXErrorDomainRequestTransaction))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXErrorCodeRequestTransactionError : NSInteger {
    CXErrorCodeRequestTransactionErrorUnknown = 0,
    CXErrorCodeRequestTransactionErrorUnentitled = 1,
    CXErrorCodeRequestTransactionErrorUnknownCallProvider = 2,
    CXErrorCodeRequestTransactionErrorEmptyTransaction = 3,
    CXErrorCodeRequestTransactionErrorUnknownCallUUID = 4,
    CXErrorCodeRequestTransactionErrorCallUUIDAlreadyExists = 5,
    CXErrorCodeRequestTransactionErrorInvalidAction = 6,
    CXErrorCodeRequestTransactionErrorMaximumCallGroupsReached = 7,
    CXErrorCodeRequestTransactionErrorCallIsProtected = 8
};
enum CXErrorCodeCallDirectoryManagerError : NSInteger;
typedef enum CXErrorCodeCallDirectoryManagerError CXErrorCodeCallDirectoryManagerError;

enum __attribute__((ns_error_domain(CXErrorDomainCallDirectoryManager))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXErrorCodeCallDirectoryManagerError : NSInteger {
    CXErrorCodeCallDirectoryManagerErrorUnknown = 0,
    CXErrorCodeCallDirectoryManagerErrorNoExtensionFound = 1,
    CXErrorCodeCallDirectoryManagerErrorLoadingInterrupted = 2,
    CXErrorCodeCallDirectoryManagerErrorEntriesOutOfOrder = 3,
    CXErrorCodeCallDirectoryManagerErrorDuplicateEntries = 4,
    CXErrorCodeCallDirectoryManagerErrorMaximumEntriesExceeded = 5,
    CXErrorCodeCallDirectoryManagerErrorExtensionDisabled = 6,
    CXErrorCodeCallDirectoryManagerErrorCurrentlyLoading API_AVAILABLE(ios(10.3), macCatalyst(13.0)) = 7,
    CXErrorCodeCallDirectoryManagerErrorUnexpectedIncrementalRemoval API_AVAILABLE(ios(11.0), macCatalyst(13.0)) = 8
};
enum CXErrorCodeNotificationServiceExtensionError : NSInteger;
typedef enum CXErrorCodeNotificationServiceExtensionError CXErrorCodeNotificationServiceExtensionError;

enum __attribute__((ns_error_domain(CXErrorDomainNotificationServiceExtension))) API_AVAILABLE(ios(14.5), macCatalyst(14.5), watchos(9.0)) API_UNAVAILABLE(tvos, macos) CXErrorCodeNotificationServiceExtensionError : NSInteger {
    CXErrorCodeNotificationServiceExtensionErrorUnknown = 0,
    CXErrorCodeNotificationServiceExtensionErrorInvalidClientProcess = 1,
    CXErrorCodeNotificationServiceExtensionErrorMissingNotificationFilteringEntitlement = 2
};

#ifdef __cplusplus
}
#endif
