#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSErrorDomain SRErrorDomain API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
enum SRErrorCode : NSInteger;
typedef enum SRErrorCode SRErrorCode;

enum __attribute__((ns_error_domain(SRErrorDomain))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos) SRErrorCode : NSInteger {
    SRErrorInvalidEntitlement,
    SRErrorNoAuthorization,
    SRErrorDataInaccessible,
    SRErrorFetchRequestInvalid,
    SRErrorPromptDeclined
};

#ifdef __cplusplus
}
#endif
