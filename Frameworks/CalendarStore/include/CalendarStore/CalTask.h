#pragma once
#include <os/availability.h>
#import <CalendarStore/CalCalendarItem.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    CalPriorityNone = 0,
    CalPriorityHigh = 1,
    CalPriorityMedium = 5,
    CalPriorityLow = 9
};
typedef NSUInteger CalPriority;

@interface CalTask : CalCalendarItem
+ (id)task;
@property (copy) NSDate *dueDate API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property CalPriority priority API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property BOOL isCompleted API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy) NSDate *completedDate API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@end

#ifdef __cplusplus
}
#endif
