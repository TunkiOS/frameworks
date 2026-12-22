#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) extern const NSErrorDomain _Nonnull FSKitErrorDomain;
enum FSErrorCode : NSInteger;
typedef enum FSErrorCode FSErrorCode;

enum __attribute__((ns_error_domain(FSKitErrorDomain))) FSErrorCode : NSInteger {
    FSErrorModuleLoadFailed = 4500,
    FSErrorResourceUnrecognized = 4501,
    FSErrorResourceDamaged = 4502,
    FSErrorResourceUnusable = 4503,
    FSErrorStatusOperationInProgress = 4504,
    FSErrorStatusOperationPaused = 4505,
    FSErrorInvalidDirectoryCookie = 4506
};
enum FSDataCacheErrorCode : NSInteger;
typedef enum FSDataCacheErrorCode FSDataCacheErrorCode API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((ns_error_domain(FSKitErrorDomain))) FSDataCacheErrorCode : NSInteger {
    FSErrorInvalidCacheModeCoherency = 4510,
    FSErrorInvalidCacheTransition = 4511,
    FSErrorCacheFlushFailed = 4512,
    FSErrorCacheInvalidationFailed = 4513,
    FSErrorCacheOperationConflict = 4514
};

#ifdef __cplusplus
}
#endif
