#pragma once
#include <os/availability.h>
#import <Intents/INTaskListResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INDeleteTasksTaskListUnsupportedReason : NSInteger;
typedef enum INDeleteTasksTaskListUnsupportedReason INDeleteTasksTaskListUnsupportedReason;

enum API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 8.0)) API_UNAVAILABLE(macos, tvos) INDeleteTasksTaskListUnsupportedReason : NSInteger {
    INDeleteTasksTaskListUnsupportedReasonNoTaskListFound = 1
};

API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INDeleteTasksTaskListResolutionResult : INTaskListResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INDeleteTasksTaskListUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithTaskListResolutionResult:(nonnull INTaskListResolutionResult *)taskListResolutionResult;
@end

#ifdef __cplusplus
}
#endif
