#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// The domain of the errors that SafariServices gives.
__attribute__((visibility("default"))) extern NSString *const SFErrorDomain API_AVAILABLE(macos(10.12), ios(10.0), macCatalyst(13.4));
enum __attribute__((enum_extensibility(open))) SFErrorCode : NSInteger;
typedef enum SFErrorCode SFErrorCode;

/// What went wrong with an extension of Safari.
enum API_AVAILABLE(macos(10.12), ios(10.0), macCatalyst(13.4)) SFErrorCode : NSInteger {
    /// There is no extension with that identifier.
    SFErrorNoExtensionFound = 1,
    /// The extension gave nothing.
    SFErrorNoAttachmentFound = 2,
    /// The extension couldn't be loaded to the end.
    SFErrorLoadingInterrupted = 3,
#if !TARGET_OS_OSX
    /// Something else went wrong.
    SFErrorInternalError = 4,
    /// The program isn't allowed to do that.
    SFErrorMissingEntitlement = 5,
    /// The program tried too often.
    SFErrorMaximumAttemptsExceeded = 6,
#endif
};
#endif

#ifdef __cplusplus
}
#endif
