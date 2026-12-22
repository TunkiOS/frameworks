#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSiriAuthorizationStatus : NSInteger;
typedef enum INSiriAuthorizationStatus INSiriAuthorizationStatus;

enum API_AVAILABLE(ios(10.0), watchos(3.2), tvos(14.0)) API_UNAVAILABLE(macos) INSiriAuthorizationStatus : NSInteger {
    INSiriAuthorizationStatusNotDetermined = 0,
    INSiriAuthorizationStatusRestricted,
    INSiriAuthorizationStatusDenied,
    INSiriAuthorizationStatusAuthorized
};

#ifdef __cplusplus
}
#endif
