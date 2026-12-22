#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Cinematic/Cinematic.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain CNCinematicErrorDomain API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
enum CNCinematicErrorCode : NSInteger;
typedef enum CNCinematicErrorCode CNCinematicErrorCode;

enum __attribute__((ns_error_domain(CNCinematicErrorDomain))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) CNCinematicErrorCode : NSInteger {
    CNCinematicErrorCodeUnknown = 1,
    CNCinematicErrorCodeUnreadable = 2,
    CNCinematicErrorCodeIncomplete = 3,
    CNCinematicErrorCodeMalformed = 4,
    CNCinematicErrorCodeUnsupported = 5,
    CNCinematicErrorCodeIncompatible = 6,
    CNCinematicErrorCodeCancelled = 7,
    CNCinematicErrorCodeDownloadFailed API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0)) API_UNAVAILABLE(watchos) = 8
};

#ifdef __cplusplus
}
#endif
