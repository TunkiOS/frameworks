#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IdentityLookup/ILBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain ILMessageFilterErrorDomain API_AVAILABLE(ios(11.0), macCatalyst(13.0)) API_UNAVAILABLE(tvos, macos, watchos);
enum ILMessageFilterError : NSInteger;
typedef enum ILMessageFilterError ILMessageFilterError;

enum __attribute__((ns_error_domain(ILMessageFilterErrorDomain))) API_AVAILABLE(ios(11.0), macCatalyst(13.0)) API_UNAVAILABLE(tvos, macos, watchos) ILMessageFilterError : NSInteger {
    ILMessageFilterErrorSystem = 1,
    ILMessageFilterErrorInvalidNetworkURL = 2,
    ILMessageFilterErrorNetworkURLUnauthorized = 3,
    ILMessageFilterErrorNetworkRequestFailed = 4,
    ILMessageFilterErrorRedundantNetworkDeferral = 5
};

#ifdef __cplusplus
}
#endif
