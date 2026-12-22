#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SoundAnalysis/SNDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const SNErrorDomain API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
enum SNErrorCode : NSInteger;
typedef enum SNErrorCode SNErrorCode API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));

enum __attribute__((ns_error_domain(SNErrorDomain))) SNErrorCode : NSInteger {
    SNErrorCodeUnknownError = 1,
    SNErrorCodeOperationFailed,
    SNErrorCodeInvalidFormat,
    SNErrorCodeInvalidModel,
    SNErrorCodeInvalidFile
};

#ifdef __cplusplus
}
#endif
