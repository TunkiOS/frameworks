#pragma once
#include <os/availability.h>
#import <Intents/INTaskResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSnoozeTasksTaskUnsupportedReason : NSInteger;
typedef enum INSnoozeTasksTaskUnsupportedReason INSnoozeTasksTaskUnsupportedReason;

/// Why the task in a request can't be used.
enum API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos) INSnoozeTasksTaskUnsupportedReason : NSInteger {
    /// No tasks found.
    INSnoozeTasksTaskUnsupportedReasonNoTasksFound = 1
};

/// What an app makes of the task in a request of one kind.
API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSnoozeTasksTaskResolutionResult : INTaskResolutionResult
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INSnoozeTasksTaskUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithTaskResolutionResult:(nonnull INTaskResolutionResult *)taskResolutionResult;
@end

#ifdef __cplusplus
}
#endif
