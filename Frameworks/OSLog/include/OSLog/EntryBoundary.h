#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogEntryBoundary : OSLogEntry
@end

#endif

#ifdef __cplusplus
}
#endif
