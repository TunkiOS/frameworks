#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSiriAuthorizationStatus : NSInteger;
typedef enum INSiriAuthorizationStatus INSiriAuthorizationStatus;

/// Whether an app may take requests.
enum API_AVAILABLE(ios(10.0), watchos(3.2), tvos(14.0)) API_UNAVAILABLE(macos) INSiriAuthorizationStatus : NSInteger {
    /// The user hasn't been asked.
    INSiriAuthorizationStatusNotDetermined = 0,
    /// The user can't allow it.
    INSiriAuthorizationStatusRestricted,
    /// No.
    INSiriAuthorizationStatusDenied,
    /// The user allows it.
    INSiriAuthorizationStatusAuthorized
};

#ifdef __cplusplus
}
#endif
