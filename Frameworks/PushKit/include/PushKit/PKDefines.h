#pragma once
#import <Foundation/Foundation.h>

/// Public C and Objective-C symbol visibility.
#ifdef __cplusplus
#define PK_EXPORT extern "C" __attribute__((visibility("default")))
#else
#define PK_EXPORT extern __attribute__((visibility("default")))
#endif

/// A category of push notification.
typedef NSString *PKPushType NS_STRING_ENUM;
