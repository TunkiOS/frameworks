#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <QuickLookThumbnailing/QLThumbnailingBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain QLThumbnailErrorDomain API_AVAILABLE(macos(10.15), ios(13.0));
enum QLThumbnailError : NSInteger;
typedef enum QLThumbnailError QLThumbnailError;

enum __attribute__((ns_error_domain(QLThumbnailErrorDomain))) API_AVAILABLE(macos(10.15), ios(13.0)) QLThumbnailError : NSInteger {
    QLThumbnailErrorGenerationFailed,
    QLThumbnailErrorSavingToURLFailed,
    QLThumbnailErrorNoCachedThumbnail,
    QLThumbnailErrorNoCloudThumbnail,
    QLThumbnailErrorRequestInvalid,
    QLThumbnailErrorRequestCancelled
};

#ifdef __cplusplus
}
#endif
