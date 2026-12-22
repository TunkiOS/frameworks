#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos, watchos)
@interface CAInterDeviceAudioViewController : NSViewController
@end

#ifdef __cplusplus
}
#endif
