#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PKIssuerProvisioningExtensionAuthorizationResult : NSInteger;
typedef enum PKIssuerProvisioningExtensionAuthorizationResult PKIssuerProvisioningExtensionAuthorizationResult;

enum API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos, macos) PKIssuerProvisioningExtensionAuthorizationResult : NSInteger {
    PKIssuerProvisioningExtensionAuthorizationResultCanceled,
    PKIssuerProvisioningExtensionAuthorizationResultAuthorized
};

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol PKIssuerProvisioningExtensionAuthorizationProviding <NSObject>
@property (copy, nonatomic, nullable) void (^completionHandler)(PKIssuerProvisioningExtensionAuthorizationResult);
@end

#ifdef __cplusplus
}
#endif
