#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) __attribute__((weak_import)) extern NSString *const MCErrorDomain API_DEPRECATED("No longer supported.", macos(10.10, 27.0), ios(7.0, 27.0), tvos(10.0, 27.0));
enum __attribute__((enum_extensibility(open))) MCErrorCode : NSInteger;
typedef enum MCErrorCode MCErrorCode;

enum API_DEPRECATED("No longer supported.", macos(10.10, 27.0), ios(7.0, 27.0), tvos(10.0, 27.0)) MCErrorCode : NSInteger {
    MCErrorUnknown = 0,
    MCErrorNotConnected = 1,
    MCErrorInvalidParameter = 2,
    MCErrorUnsupported = 3,
    MCErrorTimedOut = 4,
    MCErrorCancelled = 5,
    MCErrorUnavailable = 6
};

#ifdef __cplusplus
}
#endif
