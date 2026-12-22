#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// A division in the log, such as a start of the system.
API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogEntryBoundary : OSLogEntry
@end

#endif

#ifdef __cplusplus
}
#endif
