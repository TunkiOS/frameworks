#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) OSLogEntryLogLevel : NSInteger;
typedef enum OSLogEntryLogLevel OSLogEntryLogLevel;

enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogEntryLog.Level"))) OSLogEntryLogLevel : NSInteger {
    OSLogEntryLogLevelUndefined,
    OSLogEntryLogLevelDebug,
    OSLogEntryLogLevelInfo,
    OSLogEntryLogLevelNotice,
    OSLogEntryLogLevelError,
    OSLogEntryLogLevelFault
};
#else

enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogEntryLog.Level"))) {
    OSLogEntryLogLevelUndefined,
    OSLogEntryLogLevelDebug,
    OSLogEntryLogLevelInfo,
    OSLogEntryLogLevelNotice,
    OSLogEntryLogLevelError,
    OSLogEntryLogLevelFault
};
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogEntryLog : OSLogEntry <OSLogEntryFromProcess, OSLogEntryWithPayload>
@property (readonly, nonatomic) OSLogEntryLogLevel level API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@end

#endif

#ifdef __cplusplus
}
#endif
