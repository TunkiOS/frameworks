#pragma once
#include <os/availability.h>
#include <Accessibility/AXFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) extern NSString * _Nonnull AXNameFromColor(CGColorRef _Nonnull color) API_AVAILABLE(ios(14.0), tvos(14.0), watchos(7.0), macos(11.0));
#endif

#ifdef __cplusplus
}
#endif
