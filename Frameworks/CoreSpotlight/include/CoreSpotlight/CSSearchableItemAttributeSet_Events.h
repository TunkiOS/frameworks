#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Events and things to do.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSEvents)
/// When it has to be done.
@property (strong, nullable) NSDate *dueDate;
/// When it was done.
@property (strong, nullable) NSDate *completionDate;
/// When it starts.
@property (strong, nullable) NSDate *startDate;
/// When it ends.
@property (strong, nullable) NSDate *endDate;
/// Other dates that matter.
@property (copy, nullable) NSArray<NSDate *> *importantDates;
/// Whether it takes whole days.
@property (strong, nullable) NSNumber *allDay;
@end

#ifdef __cplusplus
}
#endif
