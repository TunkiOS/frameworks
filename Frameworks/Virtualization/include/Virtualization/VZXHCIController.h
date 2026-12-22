#pragma once
#include <os/availability.h>
#import <Virtualization/VZUSBController.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0))
@interface VZXHCIController : VZUSBController
@end

#ifdef __cplusplus
}
#endif
