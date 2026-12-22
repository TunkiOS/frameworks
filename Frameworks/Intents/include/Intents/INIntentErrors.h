#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of this framework's errors.
__attribute__((visibility("default"))) extern NSString *const INIntentErrorDomain API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0));
enum __attribute__((enum_extensibility(open))) INIntentErrorCode : NSInteger;
typedef enum INIntentErrorCode INIntentErrorCode;

/// What can go wrong.
enum API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0)) INIntentErrorCode : NSInteger {
    /// What went wrong: interaction operation not supported.
    INIntentErrorInteractionOperationNotSupported = 1900,
    /// What went wrong: donating interaction.
    INIntentErrorDonatingInteraction = 1901,
    /// What went wrong: deleting all interactions.
    INIntentErrorDeletingAllInteractions = 1902,
    /// What went wrong: deleting interaction with identifiers.
    INIntentErrorDeletingInteractionWithIdentifiers = 1903,
    /// What went wrong: deleting interaction with group identifier.
    INIntentErrorDeletingInteractionWithGroupIdentifier = 1904,
    /// What went wrong: intent supported by multiple extension.
    INIntentErrorIntentSupportedByMultipleExtension = 2001,
    /// What went wrong: restricted intents not supported by extension.
    INIntentErrorRestrictedIntentsNotSupportedByExtension = 2002,
    /// What went wrong: no handler provided for intent.
    INIntentErrorNoHandlerProvidedForIntent = 2003,
    /// What went wrong: invalid intent name.
    INIntentErrorInvalidIntentName = 2004,
    /// What went wrong: no app available.
    INIntentErrorNoAppAvailable = 2005,
    /// What went wrong: request timed out.
    INIntentErrorRequestTimedOut = 3001,
    /// What went wrong: missing information.
    INIntentErrorMissingInformation = 3002,
    /// What went wrong: invalid user vocabulary file location.
    INIntentErrorInvalidUserVocabularyFileLocation = 4000,
    /// What went wrong: extension launching timeout.
    INIntentErrorExtensionLaunchingTimeout = 5000,
    /// What went wrong: extension bring up failed.
    INIntentErrorExtensionBringUpFailed = 5001,
    /// What went wrong: image generic.
    INIntentErrorImageGeneric = 6000,
    /// What went wrong: image no service available.
    INIntentErrorImageNoServiceAvailable = 6001,
    /// What went wrong: image storage failed.
    INIntentErrorImageStorageFailed = 6002,
    /// What went wrong: image loading failed.
    INIntentErrorImageLoadingFailed = 6003,
    /// What went wrong: image retrieval failed.
    INIntentErrorImageRetrievalFailed = 6004,
    /// What went wrong: image proxy loop.
    INIntentErrorImageProxyLoop = 6005,
    /// What went wrong: image proxy invalid.
    INIntentErrorImageProxyInvalid = 6006,
    /// What went wrong: image proxy timeout.
    INIntentErrorImageProxyTimeout = 6007,
    /// What went wrong: image service failure.
    INIntentErrorImageServiceFailure = 6008,
    /// What went wrong: image scaling failed.
    INIntentErrorImageScalingFailed = 6009,
    /// What went wrong: permission denied.
    INIntentErrorPermissionDenied = 6010,
    /// What went wrong: voice shortcut creation failed.
    INIntentErrorVoiceShortcutCreationFailed = 7000,
    /// What went wrong: voice shortcut get failed.
    INIntentErrorVoiceShortcutGetFailed = 7001,
    /// What went wrong: voice shortcut delete failed.
    INIntentErrorVoiceShortcutDeleteFailed = 7002,
    /// What went wrong: encoding generic.
    INIntentErrorEncodingGeneric = 8000,
    /// What went wrong: encoding failed.
    INIntentErrorEncodingFailed = 8001,
    /// What went wrong: decoding generic.
    INIntentErrorDecodingGeneric = 9000,
    /// What went wrong: unable to create app intent representation.
    INIntentErrorUnableToCreateAppIntentRepresentation = 10000,
    /// What went wrong: no app intent.
    INIntentErrorNoAppIntent = 10001
};

#ifdef __cplusplus
}
#endif
