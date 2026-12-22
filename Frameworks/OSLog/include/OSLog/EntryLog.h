#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) OSLogEntryLogLevel : NSInteger;
typedef enum OSLogEntryLogLevel OSLogEntryLogLevel;

/// How important a message is.
enum API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_name("OSLogEntryLog.Level"))) OSLogEntryLogLevel : NSInteger {
    /// It isn't known.
    OSLogEntryLogLevelUndefined,
    /// Only useful while a program is being debugged.
    OSLogEntryLogLevelDebug,
    /// Helpful, but not needed to find a fault.
    OSLogEntryLogLevelInfo,
    /// What every message is that says nothing else.
    OSLogEntryLogLevelNotice,
    /// Something went wrong in the program.
    OSLogEntryLogLevelError,
    /// Something is wrong with the program itself or with the system.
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

/// A message.
API_AVAILABLE(macos(10.15), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default")))
@interface OSLogEntryLog : OSLogEntry <OSLogEntryFromProcess, OSLogEntryWithPayload>
/// How important it is.
@property (readonly, nonatomic) OSLogEntryLogLevel level API_AVAILABLE(ios(15.0), macos(10.15), tvos(15.0), watchos(8.0));
@end

#endif

#ifdef __cplusplus
}
#endif
