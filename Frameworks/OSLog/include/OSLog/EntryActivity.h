#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// The start of an activity.
API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogEntryActivity : OSLogEntry <OSLogEntryFromProcess>
/// The activity that this one started in, or 0.
@property (readonly, nonatomic) os_activity_id_t parentActivityIdentifier API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@end

#endif

#ifdef __cplusplus
}
#endif
