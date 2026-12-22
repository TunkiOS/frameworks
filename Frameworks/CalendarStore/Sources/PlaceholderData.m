// The constants CalendarStore exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <CalendarStore/CalendarStore.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const CalAlarmActionDisplay = @"DISPLAY";
NSString *const CalAlarmActionEmail = @"EMAIL";
NSString *const CalAlarmActionProcedure = @"PROCEDURE";
NSString *const CalAlarmActionSound = @"AUDIO";
NSString *const CalAttendeeStatusAccepted = @"ACCEPTED";
NSString *const CalAttendeeStatusDeclined = @"DECLINED";
NSString *const CalAttendeeStatusNeedsAction = @"NEEDS-ACTION";
NSString *const CalAttendeeStatusTentative = @"TENTATIVE";
NSString *const CalCalendarStoreErrorDomain = @"CalCalendarStoreErrorDomain";
NSString *const CalCalendarTypeBirthday = @"Birthday";
NSString *const CalCalendarTypeCalDAV = @"CalDAV";
NSString *const CalCalendarTypeExchange = @"Exchange";
NSString *const CalCalendarTypeIMAP = @"IMAP";
NSString *const CalCalendarTypeLocal = @"Local";
NSString *const CalCalendarTypeSubscription = @"Subscription";
NSString *const CalCalendarsChangedExternallyNotification = @"CalCalendarsChangedExternallyNotification";
NSString *const CalCalendarsChangedNotification = @"CalCalendarsChangedNotification";
const NSUInteger CalDefaultRecurrenceInterval = 1;
NSString *const CalDeletedRecordsKey = @"CalDeletedRecordsKey";
NSString *const CalEventsChangedExternallyNotification = @"CalEventsChangedExternallyNotification";
NSString *const CalEventsChangedNotification = @"CalEventsChangedNotification";
NSString *const CalInsertedRecordsKey = @"CalInsertedRecordsKey";
NSString *const CalSenderProcessIDKey = @"CalSenderProcessIDKey";
NSString *const CalTasksChangedExternallyNotification = @"CalTasksChangedExternallyNotification";
NSString *const CalTasksChangedNotification = @"CalTasksChangedNotification";
NSString *const CalUpdatedRecordsKey = @"CalUpdatedRecordsKey";
NSString *const CalUserUIDKey = @"CalUserUIDKey";
