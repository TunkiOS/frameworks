#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SRAuthorizationStatus : NSInteger;
typedef enum SRAuthorizationStatus SRAuthorizationStatus;

enum API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos) SRAuthorizationStatus : NSInteger {
    SRAuthorizationStatusNotDetermined = 0,
    SRAuthorizationStatusAuthorized,
    SRAuthorizationStatusDenied
};

#ifdef __cplusplus
}
#endif
