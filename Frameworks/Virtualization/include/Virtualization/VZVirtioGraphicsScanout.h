#pragma once
#include <os/availability.h>
#import <Virtualization/VZGraphicsDisplay.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0))
@interface VZVirtioGraphicsScanout : VZGraphicsDisplay
@end

#ifdef __cplusplus
}
#endif
