#pragma once
#include <os/availability.h>
#import <Intents/INTaskResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INDeleteTasksTaskUnsupportedReason : NSInteger;
typedef enum INDeleteTasksTaskUnsupportedReason INDeleteTasksTaskUnsupportedReason;

enum API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 8.0)) API_UNAVAILABLE(macos, tvos) INDeleteTasksTaskUnsupportedReason : NSInteger {
    INDeleteTasksTaskUnsupportedReasonNoTasksFound = 1,
    INDeleteTasksTaskUnsupportedReasonNoTasksInApp
};

API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INDeleteTasksTaskResolutionResult : INTaskResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INDeleteTasksTaskUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithTaskResolutionResult:(nonnull INTaskResolutionResult *)taskResolutionResult;
@end

#ifdef __cplusplus
}
#endif
