#pragma once
#include <os/availability.h>
#include <WebKit/WKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0))
@interface WKDOMNodeSnapshot : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#else
API_UNAVAILABLE(ios) int (id);
#endif

#ifdef __cplusplus
}
#endif
