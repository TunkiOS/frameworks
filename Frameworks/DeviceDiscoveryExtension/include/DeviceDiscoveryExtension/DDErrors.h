#pragma once
#include <os/availability.h>
#import <DeviceDiscoveryExtension/DeviceDiscoveryExtension.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0)) __attribute__((visibility("default"))) extern NSString *const _Nonnull DDErrorDomain;
enum DDErrorCode : NSInteger;
typedef enum DDErrorCode DDErrorCode;

enum __attribute__((ns_error_domain(DDErrorDomain))) API_AVAILABLE(ios(16.0)) DDErrorCode : NSInteger {
    DDErrorCodeSuccess = 0,
    DDErrorCodeUnknown = 350000,
    DDErrorCodeBadParameter = 350001,
    DDErrorCodeUnsupported = 350002,
    DDErrorCodeTimeout = 350003,
    DDErrorCodeInternal = 350004,
    DDErrorCodeMissingEntitlement = 350005,
    DDErrorCodePermission = 350006,
    DDErrorCodeNext
};
typedef NSError * _Nullable __autoreleasing * _Nullable DDErrorOutType API_AVAILABLE(ios(16.0));
typedef void (^DDErrorHandler)(NSError * _Nullable) API_AVAILABLE(ios(16.0));

#ifdef __cplusplus
}
#endif
