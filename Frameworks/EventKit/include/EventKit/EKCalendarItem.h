#pragma once
#include <os/availability.h>
#import <EventKit/EKObject.h>
#import <EventKit/EventKitDefines.h>

@class EKRecurrenceRule;
@class EKAlarm;
@class EKCalendar;
@class EKParticipant;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKCalendarItem : EKObject
@property (readonly, nonatomic) NSString *UUID API_UNAVAILABLE(macos);
@property (nonatomic, strong, null_unspecified) EKCalendar *calendar;
@property (readonly, nonatomic) NSString *calendarItemIdentifier API_AVAILABLE(macos(10.8));
@property (readonly, nonatomic, null_unspecified) NSString *calendarItemExternalIdentifier API_AVAILABLE(macos(10.8));
@property (copy, nonatomic, null_unspecified) NSString *title;
@property (copy, nonatomic, nullable) NSString *location;
@property (copy, nonatomic, nullable) NSString *notes;
@property (copy, nonatomic, nullable) NSURL *URL API_AVAILABLE(macos(10.8));
@property (readonly, nonatomic, nullable) NSDate *lastModifiedDate;
@property (readonly, nonatomic, strong, nullable) NSDate *creationDate API_AVAILABLE(macos(10.8));
@property (copy, nonatomic, nullable) NSTimeZone *timeZone API_AVAILABLE(macos(10.8));
@property (readonly, nonatomic) BOOL hasAlarms API_AVAILABLE(macos(10.8));
@property (readonly, nonatomic) BOOL hasRecurrenceRules API_AVAILABLE(macos(10.8));
@property (readonly, nonatomic) BOOL hasAttendees API_AVAILABLE(macos(10.8));
@property (readonly, nonatomic) BOOL hasNotes API_AVAILABLE(macos(10.8));
@property (readonly, nonatomic, nullable) NSArray<__kindof EKParticipant *> *attendees;
@property (copy, nonatomic, nullable) NSArray<EKAlarm *> *alarms;
- (void)addAlarm:(nonnull EKAlarm *)alarm;
- (void)removeAlarm:(nonnull EKAlarm *)alarm;
@property (copy, nonatomic, nullable) NSArray<EKRecurrenceRule *> *recurrenceRules API_AVAILABLE(macos(10.8));
- (void)addRecurrenceRule:(nonnull EKRecurrenceRule *)rule;
- (void)removeRecurrenceRule:(nonnull EKRecurrenceRule *)rule;
@end

#ifdef __cplusplus
}
#endif
