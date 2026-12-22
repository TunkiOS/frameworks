#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SAAuthorizationStatus : NSInteger;
typedef enum SAAuthorizationStatus SAAuthorizationStatus API_AVAILABLE(ios(16.0), macos(13.0), watchos(10.1)) API_UNAVAILABLE(tvos);

enum SAAuthorizationStatus : NSInteger {
    SAAuthorizationStatusNotDetermined = 0,
    SAAuthorizationStatusDenied,
    SAAuthorizationStatusAuthorized
};

#ifdef __cplusplus
}
#endif
