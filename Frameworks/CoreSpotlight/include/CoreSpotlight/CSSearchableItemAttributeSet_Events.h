#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSEvents)
@property (strong, nullable) NSDate *dueDate;
@property (strong, nullable) NSDate *completionDate;
@property (strong, nullable) NSDate *startDate;
@property (strong, nullable) NSDate *endDate;
@property (copy, nullable) NSArray<NSDate *> *importantDates;
@property (strong, nullable) NSNumber *allDay;
@end

#ifdef __cplusplus
}
#endif
