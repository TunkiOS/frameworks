#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Social/SocialDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const SLServiceTypeTwitter API_DEPRECATED("No longer supported.", macos(10.8, 10.13));
__attribute__((visibility("default"))) extern NSString *const SLServiceTypeFacebook API_DEPRECATED("No longer supported.", macos(10.8, 10.13));
__attribute__((visibility("default"))) extern NSString *const SLServiceTypeSinaWeibo API_DEPRECATED("No longer supported.", macos(10.8, 10.13));
__attribute__((visibility("default"))) extern NSString *const SLServiceTypeTencentWeibo API_DEPRECATED("No longer supported.", macos(10.8, 10.13));
__attribute__((visibility("default"))) extern NSString *const SLServiceTypeLinkedIn API_DEPRECATED("No longer supported.", macos(10.8, 10.13));

#ifdef __cplusplus
}
#endif
