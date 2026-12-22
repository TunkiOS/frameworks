#pragma once
#include <os/availability.h>
#import <Intents/INAddTasksIntent.h>

/// Older ways to make a request to add tasks.
@interface INAddTasksIntent(Deprecated)
/// Makes one from the given parts.
- (nonnull instancetype)initWithTargetTaskList:(nullable INTaskList *)targetTaskList taskTitles:(nullable NSArray<INSpeakableString *> *)taskTitles spatialEventTrigger:(nullable INSpatialEventTrigger *)spatialEventTrigger temporalEventTrigger:(nullable INTemporalEventTrigger *)temporalEventTrigger API_DEPRECATED("No longer supported.", ios(11.0, 13.0), watchos(4.0, 6.0));
@end
