#pragma once
#include <os/availability.h>
#import <Intents/INSetTaskAttributeIntent.h>

/// Older ways to make a request to set task attribute.
@interface INSetTaskAttributeIntent(Deprecated)
/// Makes one from the given parts.
- (nonnull instancetype)initWithTargetTask:(nullable INTask *)targetTask status:(INTaskStatus)status spatialEventTrigger:(nullable INSpatialEventTrigger *)spatialEventTrigger temporalEventTrigger:(nullable INTemporalEventTrigger *)temporalEventTrigger API_DEPRECATED("No longer supported.", ios(11.0, 13.0), watchos(4.0, 6.0));
@end
