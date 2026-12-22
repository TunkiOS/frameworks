#pragma once
#include <os/availability.h>
#import <Foundation/NSObjCRuntime.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) EKAuthorizationStatus : NSInteger;
typedef enum EKAuthorizationStatus EKAuthorizationStatus;

enum API_AVAILABLE(macos(10.9)) EKAuthorizationStatus : NSInteger {
    EKAuthorizationStatusNotDetermined = 0,
    EKAuthorizationStatusRestricted,
    EKAuthorizationStatusDenied,
    EKAuthorizationStatusFullAccess API_AVAILABLE(macos(14.0)),
    EKAuthorizationStatusWriteOnly API_AVAILABLE(macos(14.0)),
    EKAuthorizationStatusAuthorized API_DEPRECATED("No longer supported.", macos(10.0, 14.0)) = EKAuthorizationStatusFullAccess
};
enum __attribute__((enum_extensibility(open))) EKWeekday : NSInteger;
typedef enum EKWeekday EKWeekday;

enum EKWeekday : NSInteger {
    EKWeekdaySunday = 1,
    EKWeekdayMonday,
    EKWeekdayTuesday,
    EKWeekdayWednesday,
    EKWeekdayThursday,
    EKWeekdayFriday,
    EKWeekdaySaturday,
    EKSunday API_DEPRECATED("No longer supported.", macos(10.8, 10.11)) = EKWeekdaySunday,
    EKMonday API_DEPRECATED("No longer supported.", macos(10.8, 10.11)) = EKWeekdayMonday,
    EKTuesday API_DEPRECATED("No longer supported.", macos(10.8, 10.11)) = EKWeekdayTuesday,
    EKWednesday API_DEPRECATED("No longer supported.", macos(10.8, 10.11)) = EKWeekdayWednesday,
    EKThursday API_DEPRECATED("No longer supported.", macos(10.8, 10.11)) = EKWeekdayThursday,
    EKFriday API_DEPRECATED("No longer supported.", macos(10.8, 10.11)) = EKWeekdayFriday,
    EKSaturday API_DEPRECATED("No longer supported.", macos(10.8, 10.11)) = EKWeekdaySaturday
};
enum __attribute__((enum_extensibility(open))) EKRecurrenceFrequency : NSInteger;
typedef enum EKRecurrenceFrequency EKRecurrenceFrequency;

enum EKRecurrenceFrequency : NSInteger {
    EKRecurrenceFrequencyDaily,
    EKRecurrenceFrequencyWeekly,
    EKRecurrenceFrequencyMonthly,
    EKRecurrenceFrequencyYearly
};
enum __attribute__((enum_extensibility(open))) EKParticipantType : NSInteger;
typedef enum EKParticipantType EKParticipantType;

enum EKParticipantType : NSInteger {
    EKParticipantTypeUnknown,
    EKParticipantTypePerson,
    EKParticipantTypeRoom,
    EKParticipantTypeResource,
    EKParticipantTypeGroup
};
enum __attribute__((enum_extensibility(open))) EKParticipantRole : NSInteger;
typedef enum EKParticipantRole EKParticipantRole;

enum EKParticipantRole : NSInteger {
    EKParticipantRoleUnknown,
    EKParticipantRoleRequired,
    EKParticipantRoleOptional,
    EKParticipantRoleChair,
    EKParticipantRoleNonParticipant
};
enum __attribute__((enum_extensibility(open))) EKParticipantScheduleStatus : NSInteger;
typedef enum EKParticipantScheduleStatus EKParticipantScheduleStatus;

enum EKParticipantScheduleStatus : NSInteger {
    EKParticipantScheduleStatusNone,
    EKParticipantScheduleStatusPending,
    EKParticipantScheduleStatusSent,
    EKParticipantScheduleStatusDelivered,
    EKParticipantScheduleStatusRecipientNotRecognized,
    EKParticipantScheduleStatusNoPrivileges,
    EKParticipantScheduleStatusDeliveryFailed,
    EKParticipantScheduleStatusCannotDeliver,
    EKParticipantScheduleStatusRecipientNotAllowed
};
enum __attribute__((enum_extensibility(open))) EKParticipantStatus : NSInteger;
typedef enum EKParticipantStatus EKParticipantStatus;

enum EKParticipantStatus : NSInteger {
    EKParticipantStatusUnknown,
    EKParticipantStatusPending,
    EKParticipantStatusAccepted,
    EKParticipantStatusDeclined,
    EKParticipantStatusTentative,
    EKParticipantStatusDelegated,
    EKParticipantStatusCompleted,
    EKParticipantStatusInProcess
};
enum __attribute__((enum_extensibility(open))) EKCalendarType : NSInteger;
typedef enum EKCalendarType EKCalendarType;

enum EKCalendarType : NSInteger {
    EKCalendarTypeLocal,
    EKCalendarTypeCalDAV,
    EKCalendarTypeExchange,
    EKCalendarTypeSubscription,
    EKCalendarTypeBirthday
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) EKCalendarEventAvailabilityMask : NSUInteger;
typedef enum EKCalendarEventAvailabilityMask EKCalendarEventAvailabilityMask;

enum EKCalendarEventAvailabilityMask : NSUInteger {
    EKCalendarEventAvailabilityNone = 0,
    EKCalendarEventAvailabilityBusy = (1 << 0),
    EKCalendarEventAvailabilityFree = (1 << 1),
    EKCalendarEventAvailabilityTentative = (1 << 2),
    EKCalendarEventAvailabilityUnavailable = (1 << 3)
};
enum __attribute__((enum_extensibility(open))) EKSourceType : NSInteger;
typedef enum EKSourceType EKSourceType;

enum EKSourceType : NSInteger {
    EKSourceTypeLocal,
    EKSourceTypeExchange,
    EKSourceTypeCalDAV,
    EKSourceTypeMobileMe,
    EKSourceTypeSubscribed,
    EKSourceTypeBirthdays
};
enum __attribute__((enum_extensibility(open))) EKEntityType : NSUInteger;
typedef enum EKEntityType EKEntityType;

enum EKEntityType : NSUInteger {
    EKEntityTypeEvent,
    EKEntityTypeReminder
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) EKEntityMask : NSUInteger;
typedef enum EKEntityMask EKEntityMask;

enum EKEntityMask : NSUInteger {
    EKEntityMaskEvent = (1 << EKEntityTypeEvent),
    EKEntityMaskReminder = (1 << EKEntityTypeReminder)
};
enum __attribute__((enum_extensibility(open))) EKAlarmProximity : NSInteger;
typedef enum EKAlarmProximity EKAlarmProximity;

enum EKAlarmProximity : NSInteger {
    EKAlarmProximityNone,
    EKAlarmProximityEnter,
    EKAlarmProximityLeave
};
enum __attribute__((enum_extensibility(open))) EKAlarmType : NSInteger;
typedef enum EKAlarmType EKAlarmType;

enum EKAlarmType : NSInteger {
    EKAlarmTypeDisplay,
    EKAlarmTypeAudio,
    EKAlarmTypeProcedure,
    EKAlarmTypeEmail
};
enum __attribute__((enum_extensibility(open))) EKReminderPriority : NSUInteger;
typedef enum EKReminderPriority EKReminderPriority;

enum EKReminderPriority : NSUInteger {
    EKReminderPriorityNone = 0,
    EKReminderPriorityHigh = 1,
    EKReminderPriorityMedium = 5,
    EKReminderPriorityLow = 9
};

#ifdef __cplusplus
}
#endif
