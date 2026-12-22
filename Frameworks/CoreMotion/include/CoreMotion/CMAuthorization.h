#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CMAuthorizationStatus : NSInteger;
typedef enum CMAuthorizationStatus CMAuthorizationStatus;

enum API_AVAILABLE(ios(11.0), watchos(4.0)) CMAuthorizationStatus : NSInteger {
    CMAuthorizationStatusNotDetermined = 0,
    CMAuthorizationStatusRestricted,
    CMAuthorizationStatusDenied,
    CMAuthorizationStatusAuthorized
};

#ifdef __cplusplus
}
#endif
