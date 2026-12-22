#pragma once
#include <os/availability.h>
#import <Virtualization/VZGraphicsDisplay.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0))
@interface VZMacGraphicsDisplay : VZGraphicsDisplay
@property (readonly) NSInteger pixelsPerInch;
@property (readonly, getter=isHDREnabled) BOOL HDREnabled API_AVAILABLE(macos(27.3));
@end

#ifdef __cplusplus
}
#endif
