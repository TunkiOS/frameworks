#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <EventKit/EventKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const EKErrorDomain API_AVAILABLE(macos(10.8));
enum __attribute__((enum_extensibility(open))) EKErrorCode : NSInteger;
typedef enum EKErrorCode EKErrorCode;

enum EKErrorCode : NSInteger {
    EKErrorEventNotMutable,
    EKErrorNoCalendar,
    EKErrorNoStartDate,
    EKErrorNoEndDate,
    EKErrorDatesInverted,
    EKErrorInternalFailure,
    EKErrorCalendarReadOnly,
    EKErrorDurationGreaterThanRecurrence,
    EKErrorAlarmGreaterThanRecurrence,
    EKErrorStartDateTooFarInFuture,
    EKErrorStartDateCollidesWithOtherOccurrence,
    EKErrorObjectBelongsToDifferentStore,
    EKErrorInvitesCannotBeMoved,
    EKErrorInvalidSpan,
    EKErrorCalendarHasNoSource,
    EKErrorCalendarSourceCannotBeModified,
    EKErrorCalendarIsImmutable,
    EKErrorSourceDoesNotAllowCalendarAddDelete,
    EKErrorRecurringReminderRequiresDueDate,
    EKErrorStructuredLocationsNotSupported,
    EKErrorReminderLocationsNotSupported,
    EKErrorAlarmProximityNotSupported,
    EKErrorCalendarDoesNotAllowEvents,
    EKErrorCalendarDoesNotAllowReminders,
    EKErrorSourceDoesNotAllowReminders,
    EKErrorSourceDoesNotAllowEvents,
    EKErrorPriorityIsInvalid,
    EKErrorInvalidEntityType,
    EKErrorProcedureAlarmsNotMutable,
    EKErrorEventStoreNotAuthorized,
    EKErrorOSNotSupported,
    EKErrorInvalidInviteReplyCalendar,
    EKErrorNotificationsCollectionFlagNotSet,
    EKErrorSourceMismatch,
    EKErrorNotificationCollectionMismatch,
    EKErrorNotificationSavedWithoutCollection,
    EKErrorReminderAlarmContainsEmailOrUrl,
    EKErrorLast
};

#ifdef __cplusplus
}
#endif
