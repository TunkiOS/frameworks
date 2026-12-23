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

/// How the user has set a content blocker.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10.0), macCatalyst(13.4))
@interface SFContentBlockerState : NSObject
/// Whether it is turned on.
@property (readonly, getter=isEnabled, nonatomic) BOOL enabled;
@end

#endif

#ifdef __cplusplus
}
#endif
