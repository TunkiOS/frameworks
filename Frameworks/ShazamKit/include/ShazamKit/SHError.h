#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ShazamKit/SHDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain SHErrorDomain API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
enum SHErrorCode : NSInteger;
typedef enum SHErrorCode SHErrorCode API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));

enum __attribute__((ns_error_domain(SHErrorDomain))) SHErrorCode : NSInteger {
    SHErrorCodeInvalidAudioFormat = 100,
    SHErrorCodeAudioDiscontinuity = 101,
    SHErrorCodeSignatureInvalid = 200,
    SHErrorCodeSignatureDurationInvalid = 201,
    SHErrorCodeMatchAttemptFailed = 202,
    SHErrorCodeCustomCatalogInvalid = 300,
    SHErrorCodeCustomCatalogInvalidURL = 301,
    SHErrorCodeMediaLibrarySyncFailed = 400,
    SHErrorCodeInternalError API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0)) = 500,
    SHErrorCodeMediaItemFetchFailed API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) = 600
};

#ifdef __cplusplus
}
#endif
