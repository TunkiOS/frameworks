#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const CalCalendarStoreErrorDomain API_DEPRECATED("No longer supported.", macos(10.5, 10.8));

enum {
    CalCalendarNotEditableError = 1025,
    CalDateInvalidError = 1026,
    CalCalendarNotInRepository = 1027,
    CalCalendarTitleNotUniqueError = 1028
};

#ifdef __cplusplus
}
#endif
