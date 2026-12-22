#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZUSBController;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0))
@protocol VZUSBDevice <NSObject>
@property (readonly, weak, nullable) VZUSBController *usbController;
@property (readonly, copy) NSUUID * _Nonnull uuid;
@end

#ifdef __cplusplus
}
#endif
