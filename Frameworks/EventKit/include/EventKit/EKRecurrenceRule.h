#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <EventKit/EventKitDefines.h>
#import <EventKit/EKRecurrenceEnd.h>
#import <EventKit/EKRecurrenceDayOfWeek.h>
#import <EventKit/EKTypes.h>
#import <EventKit/EKObject.h>

@class EKEventStore;
@class EKCalendarItem;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKRecurrenceRule : EKObject <NSCopying>
- (nonnull instancetype)initRecurrenceWithFrequency:(EKRecurrenceFrequency)type interval:(NSInteger)interval end:(nullable EKRecurrenceEnd *)end;
- (nonnull instancetype)initRecurrenceWithFrequency:(EKRecurrenceFrequency)type interval:(NSInteger)interval daysOfTheWeek:(nullable NSArray<EKRecurrenceDayOfWeek *> *)days daysOfTheMonth:(nullable NSArray<NSNumber *> *)monthDays monthsOfTheYear:(nullable NSArray<NSNumber *> *)months weeksOfTheYear:(nullable NSArray<NSNumber *> *)weeksOfTheYear daysOfTheYear:(nullable NSArray<NSNumber *> *)daysOfTheYear setPositions:(nullable NSArray<NSNumber *> *)setPositions end:(nullable EKRecurrenceEnd *)end;
@property (readonly, nonatomic) NSString * _Nonnull calendarIdentifier;
@property (copy, nonatomic, nullable) EKRecurrenceEnd *recurrenceEnd;
@property (readonly, nonatomic) EKRecurrenceFrequency frequency;
@property (readonly, nonatomic) NSInteger interval;
@property (readonly, nonatomic) NSInteger firstDayOfTheWeek;
@property (readonly, nonatomic, nullable) NSArray<EKRecurrenceDayOfWeek *> *daysOfTheWeek;
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *daysOfTheMonth;
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *daysOfTheYear;
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *weeksOfTheYear;
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *monthsOfTheYear;
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *setPositions;
@end

#ifdef __cplusplus
}
#endif
