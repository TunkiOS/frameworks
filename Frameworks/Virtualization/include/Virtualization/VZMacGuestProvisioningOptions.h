#pragma once
#include <os/availability.h>
#import <Virtualization/VZGuestProvisioningOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0)) __attribute__((objc_requires_property_definitions))
@interface VZMacGuestProvisioningOptions : VZGuestProvisioningOptions <NSCopying>
- (nonnull instancetype)init;
@property (readwrite, copy) NSString * _Nonnull fullName;
@property (readwrite, copy) NSString * _Nonnull username;
@property (readwrite, copy) NSString * _Nonnull password;
@property (readwrite) BOOL logsInAutomatically;
@property (readwrite) BOOL enablesRemoteLogin;
@end

#endif

#ifdef __cplusplus
}
#endif
