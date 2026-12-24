// Written for this project: Apple publishes no header for this framework. The name is in the SDK's list of exports, and the types
// are those that calls with chosen paths agree with on macOS 27.0.
#import <CoreFoundation/CoreFoundation.h>

CF_ASSUME_NONNULL_BEGIN
CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

/// A copy of a path without the names in it that could tell who the user is or what their files are called, for a report that
/// leaves the machine. Folders of the system keep their names; a user's name, and folders and files of theirs, become `*`, and a
/// file keeps its extension. An application or other bundle keeps its name and everything inside it. NULL gives NULL.
__attribute__((visibility("default"))) extern CFStringRef _Nullable CRCopySanitizedPath(CFStringRef _Nullable path, CFOptionFlags options);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END
CF_ASSUME_NONNULL_END
