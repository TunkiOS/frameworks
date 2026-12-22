#pragma once
#include <os/availability.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) VSAutoSignInAuthorization : NSInteger;
typedef enum VSAutoSignInAuthorization VSAutoSignInAuthorization;

enum __attribute__((swift_private)) API_AVAILABLE(ios(26.0), tvos(26.0), macos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos, macCatalyst) VSAutoSignInAuthorization : NSInteger {
    VSAutoSignInAuthorizationNotDetermined = 0,
    VSAutoSignInAuthorizationGranted,
    VSAutoSignInAuthorizationDenied
};

#ifdef __cplusplus
}
#endif
