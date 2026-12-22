#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <EventKit/EventKitDefines.h>
#import <EventKit/EKTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKRecurrenceDayOfWeek : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)dayOfWeek:(EKWeekday)dayOfTheWeek;
+ (nonnull instancetype)dayOfWeek:(EKWeekday)dayOfTheWeek weekNumber:(NSInteger)weekNumber;
- (nonnull id)initWithDayOfTheWeek:(EKWeekday)dayOfTheWeek weekNumber:(NSInteger)weekNumber;
@property (readonly, nonatomic) EKWeekday dayOfTheWeek;
@property (readonly, nonatomic) NSInteger weekNumber;
@end

#ifdef __cplusplus
}
#endif
