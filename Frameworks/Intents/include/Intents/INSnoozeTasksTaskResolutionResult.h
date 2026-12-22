#pragma once
#include <os/availability.h>
#import <Intents/INTaskResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSnoozeTasksTaskUnsupportedReason : NSInteger;
typedef enum INSnoozeTasksTaskUnsupportedReason INSnoozeTasksTaskUnsupportedReason;

enum API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos) INSnoozeTasksTaskUnsupportedReason : NSInteger {
    INSnoozeTasksTaskUnsupportedReasonNoTasksFound = 1
};

API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSnoozeTasksTaskResolutionResult : INTaskResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INSnoozeTasksTaskUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithTaskResolutionResult:(nonnull INTaskResolutionResult *)taskResolutionResult;
@end

#ifdef __cplusplus
}
#endif
