#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef kLSQuarantineAgentNameKey API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kLSQuarantineAgentBundleIdentifierKey API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kLSQuarantineTimeStampKey API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kLSQuarantineTypeKey API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kLSQuarantineTypeWebDownload API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kLSQuarantineTypeOtherDownload API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kLSQuarantineTypeEmailAttachment API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kLSQuarantineTypeInstantMessageAttachment API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kLSQuarantineTypeCalendarEventAttachment API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kLSQuarantineTypeOtherAttachment API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kLSQuarantineOriginURLKey API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kLSQuarantineDataURLKey API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
