#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <EventKit/EventKitDefines.h>
#import <EventKit/EKCalendarItem.h>

@class EKEventStore;
@class EKCalendar;
@class EKRecurrenceRule;
@class EKAlarm;
@class EKParticipant;
@class EKStructuredLocation;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) EKEventAvailability : NSInteger;
typedef enum EKEventAvailability EKEventAvailability;

enum EKEventAvailability : NSInteger {
    EKEventAvailabilityNotSupported = -1,
    EKEventAvailabilityBusy = 0,
    EKEventAvailabilityFree,
    EKEventAvailabilityTentative,
    EKEventAvailabilityUnavailable
};
enum __attribute__((enum_extensibility(open))) EKEventStatus : NSInteger;
typedef enum EKEventStatus EKEventStatus;

enum EKEventStatus : NSInteger {
    EKEventStatusNone = 0,
    EKEventStatusConfirmed,
    EKEventStatusTentative,
    EKEventStatusCanceled
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKEvent : EKCalendarItem
+ (nonnull EKEvent *)eventWithEventStore:(nonnull EKEventStore *)eventStore;
@property (readonly, nonatomic, null_unspecified) NSString *eventIdentifier;
@property (getter=isAllDay, nonatomic) BOOL allDay;
@property (copy, nonatomic, null_unspecified) NSDate *startDate;
@property (copy, nonatomic, null_unspecified) NSDate *endDate;
@property (copy, nonatomic, nullable) EKStructuredLocation *structuredLocation API_AVAILABLE(macos(10.11));
- (NSComparisonResult)compareStartDateWithEvent:(nonnull EKEvent *)other;
@property (readonly, nonatomic, nullable) EKParticipant *organizer;
@property (nonatomic) EKEventAvailability availability;
@property (readonly, nonatomic) EKEventStatus status;
@property (readonly, nonatomic) BOOL isDetached;
@property (readonly, nonatomic, null_unspecified) NSDate *occurrenceDate API_AVAILABLE(macos(10.8));
- (BOOL)refresh;
@property (readonly, nonatomic, nullable) NSString *birthdayContactIdentifier API_AVAILABLE(macos(10.11));
@property (readonly, nonatomic) NSInteger birthdayPersonID API_UNAVAILABLE(macos);
@property (readonly, nonatomic, nullable) NSString *birthdayPersonUniqueID API_DEPRECATED("No longer supported.", macos(10.8, 10.11));
@end

#ifdef __cplusplus
}
#endif
