#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of errors that are about nothing below.
__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull CXErrorDomain API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);
/// The domain of errors for calls that come in.
__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull CXErrorDomainIncomingCall API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);
/// The domain of errors for actions that a program asked for.
__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull CXErrorDomainRequestTransaction API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);
/// The domain of errors for extensions that block and name numbers.
__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull CXErrorDomainCallDirectoryManager API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);
/// The domain of errors for calls that a notification extension reported.
__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull CXErrorDomainNotificationServiceExtension API_AVAILABLE(ios(14.5), macCatalyst(14.5), watchos(9.0)) API_UNAVAILABLE(tvos, macos);
enum CXErrorCode : NSInteger;
typedef enum CXErrorCode CXErrorCode;

/// What went wrong.
enum __attribute__((ns_error_domain(CXErrorDomain))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXErrorCode : NSInteger {
    /// It isn't known.
    CXErrorCodeUnknownError = 0,
    /// The program lacks an entitlement.
    CXErrorCodeUnentitled API_AVAILABLE(ios(13.2), macCatalyst(13.2), watchos(9.0)) API_UNAVAILABLE(macos) = 1,
    /// An argument makes no sense.
    CXErrorCodeInvalidArgument API_AVAILABLE(ios(13.2), macCatalyst(13.2), watchos(9.0)) API_UNAVAILABLE(macos) = 2,
    /// The program doesn't say that it makes calls in the background.
    CXErrorCodeMissingVoIPBackgroundMode API_AVAILABLE(ios(14.5), macCatalyst(14.5), watchos(9.0)) API_UNAVAILABLE(tvos, macos) = 3
};
enum CXErrorCodeIncomingCallError : NSInteger;
typedef enum CXErrorCodeIncomingCallError CXErrorCodeIncomingCallError;

/// Why a call that came in isn't shown.
enum __attribute__((ns_error_domain(CXErrorDomainIncomingCall))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXErrorCodeIncomingCallError : NSInteger {
    /// It isn't known.
    CXErrorCodeIncomingCallErrorUnknown = 0,
    /// The program lacks an entitlement.
    CXErrorCodeIncomingCallErrorUnentitled = 1,
    /// There is a call with the same identifier.
    CXErrorCodeIncomingCallErrorCallUUIDAlreadyExists = 2,
    /// The user doesn't want to be disturbed.
    CXErrorCodeIncomingCallErrorFilteredByDoNotDisturb = 3,
    /// The user has blocked the caller.
    CXErrorCodeIncomingCallErrorFilteredByBlockList = 4,
    /// The screen is being shared in a way that allows no calls.
    CXErrorCodeIncomingCallErrorFilteredDuringRestrictedSharingMode = 5,
    /// The call is protected.
    CXErrorCodeIncomingCallErrorCallIsProtected = 6,
    /// Someone in the call needs protection.
    CXErrorCodeIncomingCallErrorFilteredBySensitiveParticipants = 7
};
enum CXErrorCodeRequestTransactionError : NSInteger;
typedef enum CXErrorCodeRequestTransactionError CXErrorCodeRequestTransactionError;

/// Why actions weren't carried out.
enum __attribute__((ns_error_domain(CXErrorDomainRequestTransaction))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXErrorCodeRequestTransactionError : NSInteger {
    /// It isn't known.
    CXErrorCodeRequestTransactionErrorUnknown = 0,
    /// The program lacks an entitlement.
    CXErrorCodeRequestTransactionErrorUnentitled = 1,
    /// The program has no provider.
    CXErrorCodeRequestTransactionErrorUnknownCallProvider = 2,
    /// There were no actions.
    CXErrorCodeRequestTransactionErrorEmptyTransaction = 3,
    /// There is no such call.
    CXErrorCodeRequestTransactionErrorUnknownCallUUID = 4,
    /// There is a call with the same identifier.
    CXErrorCodeRequestTransactionErrorCallUUIDAlreadyExists = 5,
    /// The call doesn't allow the action.
    CXErrorCodeRequestTransactionErrorInvalidAction = 6,
    /// There are as many calls as the provider allows.
    CXErrorCodeRequestTransactionErrorMaximumCallGroupsReached = 7,
    /// The call is protected.
    CXErrorCodeRequestTransactionErrorCallIsProtected = 8
};
enum CXErrorCodeCallDirectoryManagerError : NSInteger;
typedef enum CXErrorCodeCallDirectoryManagerError CXErrorCodeCallDirectoryManagerError;

/// Why the numbers of an extension weren't accepted.
enum __attribute__((ns_error_domain(CXErrorDomainCallDirectoryManager))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXErrorCodeCallDirectoryManagerError : NSInteger {
    /// It isn't known.
    CXErrorCodeCallDirectoryManagerErrorUnknown = 0,
    /// There is no such extension.
    CXErrorCodeCallDirectoryManagerErrorNoExtensionFound = 1,
    /// The extension ended before it was done.
    CXErrorCodeCallDirectoryManagerErrorLoadingInterrupted = 2,
    /// Numbers weren't in ascending order.
    CXErrorCodeCallDirectoryManagerErrorEntriesOutOfOrder = 3,
    /// A number came twice.
    CXErrorCodeCallDirectoryManagerErrorDuplicateEntries = 4,
    /// There were too many numbers.
    CXErrorCodeCallDirectoryManagerErrorMaximumEntriesExceeded = 5,
    /// The extension is off.
    CXErrorCodeCallDirectoryManagerErrorExtensionDisabled = 6,
    /// The extension is being asked right now.
    CXErrorCodeCallDirectoryManagerErrorCurrentlyLoading API_AVAILABLE(ios(10.3), macCatalyst(13.0)) = 7,
    /// A number was removed although all were wanted.
    CXErrorCodeCallDirectoryManagerErrorUnexpectedIncrementalRemoval API_AVAILABLE(ios(11.0), macCatalyst(13.0)) = 8
};
enum CXErrorCodeNotificationServiceExtensionError : NSInteger;
typedef enum CXErrorCodeNotificationServiceExtensionError CXErrorCodeNotificationServiceExtensionError;

/// Why a notification extension couldn't report a call.
enum __attribute__((ns_error_domain(CXErrorDomainNotificationServiceExtension))) API_AVAILABLE(ios(14.5), macCatalyst(14.5), watchos(9.0)) API_UNAVAILABLE(tvos, macos) CXErrorCodeNotificationServiceExtensionError : NSInteger {
    /// It isn't known.
    CXErrorCodeNotificationServiceExtensionErrorUnknown = 0,
    /// It wasn't a notification extension that called.
    CXErrorCodeNotificationServiceExtensionErrorInvalidClientProcess = 1,
    /// The extension lacks an entitlement.
    CXErrorCodeNotificationServiceExtensionErrorMissingNotificationFilteringEntitlement = 2
};

#ifdef __cplusplus
}
#endif
