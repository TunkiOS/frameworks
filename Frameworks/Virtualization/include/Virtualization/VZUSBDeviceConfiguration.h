#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0))
@protocol VZUSBDeviceConfiguration <NSObject>
@property (readwrite, copy) NSUUID * _Nonnull uuid;
@end

#ifdef __cplusplus
}
#endif
