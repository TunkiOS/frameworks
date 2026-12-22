#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <QuickLookThumbnailing/QLThumbnailingBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of the errors below.
__attribute__((visibility("default"))) extern const NSErrorDomain QLThumbnailErrorDomain API_AVAILABLE(macos(10.15), ios(13.0));
enum QLThumbnailError : NSInteger;
typedef enum QLThumbnailError QLThumbnailError;

/// Why there is no thumbnail.
enum __attribute__((ns_error_domain(QLThumbnailErrorDomain))) API_AVAILABLE(macos(10.15), ios(13.0)) QLThumbnailError : NSInteger {
    /// It couldn't be made.
    QLThumbnailErrorGenerationFailed,
    /// It couldn't be written to a file.
    QLThumbnailErrorSavingToURLFailed,
    /// None was made before, and only such a one was asked for.
    QLThumbnailErrorNoCachedThumbnail,
    /// The file is in the cloud, which has no thumbnail of it.
    QLThumbnailErrorNoCloudThumbnail,
    /// The request makes no sense, such as one for a file that isn't there.
    QLThumbnailErrorRequestInvalid,
    /// The request was cancelled.
    QLThumbnailErrorRequestCancelled
};

#ifdef __cplusplus
}
#endif
