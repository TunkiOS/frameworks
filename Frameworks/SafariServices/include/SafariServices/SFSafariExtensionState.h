#pragma once
#include <os/availability.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface SFSafariExtensionState : NSObject
@property (readonly, getter=isEnabled, nonatomic) BOOL enabled;
@end

#endif

#ifdef __cplusplus
}
#endif
