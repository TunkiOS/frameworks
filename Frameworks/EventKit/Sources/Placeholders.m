// Placeholder bodies for what EventKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <EventKit/EventKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "EventKit: %s is not implemented\n", name);
    abort();
}


@implementation EKAlarm
+ (nonnull EKAlarm *)alarmWithAbsoluteDate:(nonnull NSDate *)date { Stop(__func__); }
+ (nonnull EKAlarm *)alarmWithRelativeOffset:(NSTimeInterval)offset { Stop(__func__); }
- (NSTimeInterval)relativeOffset { Stop(__func__); }
- (void)setRelativeOffset:(NSTimeInterval)value { Stop(__func__); }
- (NSDate *)absoluteDate { Stop(__func__); }
- (void)setAbsoluteDate:(NSDate *)value { Stop(__func__); }
- (EKStructuredLocation *)structuredLocation { Stop(__func__); }
- (void)setStructuredLocation:(EKStructuredLocation *)value { Stop(__func__); }
- (EKAlarmProximity)proximity { Stop(__func__); }
- (void)setProximity:(EKAlarmProximity)value { Stop(__func__); }
- (EKAlarmType)type { Stop(__func__); }
- (NSString *)emailAddress { Stop(__func__); }
- (void)setEmailAddress:(NSString *)value { Stop(__func__); }
- (NSString *)soundName { Stop(__func__); }
- (void)setSoundName:(NSString *)value { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (void)setUrl:(NSURL *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation EKCalendar
+ (nonnull EKCalendar *)calendarForEntityType:(EKEntityType)entityType eventStore:(nonnull EKEventStore *)eventStore { Stop(__func__); }
- (EKSource *)source { Stop(__func__); }
- (void)setSource:(EKSource *)value { Stop(__func__); }
- (NSString *)calendarIdentifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (EKCalendarType)type { Stop(__func__); }
- (BOOL)allowsContentModifications { Stop(__func__); }
- (BOOL)isSubscribed { Stop(__func__); }
- (BOOL)isImmutable { Stop(__func__); }
- (CGColorRef)CGColor { Stop(__func__); }
- (void)setCGColor:(CGColorRef)value { Stop(__func__); }
- (NSColor *)color { Stop(__func__); }
- (void)setColor:(NSColor *)value { Stop(__func__); }
- (EKCalendarEventAvailabilityMask)supportedEventAvailabilities { Stop(__func__); }
- (EKEntityMask)allowedEntityTypes { Stop(__func__); }
@end

@implementation EKCalendarItem
- (EKCalendar *)calendar { Stop(__func__); }
- (void)setCalendar:(EKCalendar *)value { Stop(__func__); }
- (NSString *)calendarItemIdentifier { Stop(__func__); }
- (NSString *)calendarItemExternalIdentifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)location { Stop(__func__); }
- (void)setLocation:(NSString *)value { Stop(__func__); }
- (NSString *)notes { Stop(__func__); }
- (void)setNotes:(NSString *)value { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (void)setURL:(NSURL *)value { Stop(__func__); }
- (NSDate *)lastModifiedDate { Stop(__func__); }
- (NSDate *)creationDate { Stop(__func__); }
- (NSTimeZone *)timeZone { Stop(__func__); }
- (void)setTimeZone:(NSTimeZone *)value { Stop(__func__); }
- (BOOL)hasAlarms { Stop(__func__); }
- (BOOL)hasRecurrenceRules { Stop(__func__); }
- (BOOL)hasAttendees { Stop(__func__); }
- (BOOL)hasNotes { Stop(__func__); }
- (NSArray<__kindof EKParticipant *> *)attendees { Stop(__func__); }
- (NSArray<EKAlarm *> *)alarms { Stop(__func__); }
- (void)setAlarms:(NSArray<EKAlarm *> *)value { Stop(__func__); }
- (void)addAlarm:(nonnull EKAlarm *)alarm { Stop(__func__); }
- (void)removeAlarm:(nonnull EKAlarm *)alarm { Stop(__func__); }
- (NSArray<EKRecurrenceRule *> *)recurrenceRules { Stop(__func__); }
- (void)setRecurrenceRules:(NSArray<EKRecurrenceRule *> *)value { Stop(__func__); }
- (void)addRecurrenceRule:(nonnull EKRecurrenceRule *)rule { Stop(__func__); }
- (void)removeRecurrenceRule:(nonnull EKRecurrenceRule *)rule { Stop(__func__); }
@end

@implementation EKEvent
+ (nonnull EKEvent *)eventWithEventStore:(nonnull EKEventStore *)eventStore { Stop(__func__); }
- (NSString *)eventIdentifier { Stop(__func__); }
- (BOOL)isAllDay { Stop(__func__); }
- (void)setAllDay:(BOOL)value { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (void)setStartDate:(NSDate *)value { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (void)setEndDate:(NSDate *)value { Stop(__func__); }
- (EKStructuredLocation *)structuredLocation { Stop(__func__); }
- (void)setStructuredLocation:(EKStructuredLocation *)value { Stop(__func__); }
- (NSComparisonResult)compareStartDateWithEvent:(nonnull EKEvent *)other { Stop(__func__); }
- (EKParticipant *)organizer { Stop(__func__); }
- (EKEventAvailability)availability { Stop(__func__); }
- (void)setAvailability:(EKEventAvailability)value { Stop(__func__); }
- (EKEventStatus)status { Stop(__func__); }
- (BOOL)isDetached { Stop(__func__); }
- (NSDate *)occurrenceDate { Stop(__func__); }
- (BOOL)refresh { Stop(__func__); }
- (NSString *)birthdayContactIdentifier { Stop(__func__); }
- (NSString *)birthdayPersonUniqueID { Stop(__func__); }
@end

@implementation EKEventStore
+ (EKAuthorizationStatus)authorizationStatusForEntityType:(EKEntityType)entityType { Stop(__func__); }
- (nonnull id)initWithAccessToEntityTypes:(EKEntityMask)entityTypes { Stop(__func__); }
- (nonnull id)init { Stop(__func__); }
- (nonnull instancetype)initWithSources:(nonnull NSArray<EKSource *> *)sources { Stop(__func__); }
- (void)requestFullAccessToEventsWithCompletion:(nonnull EKEventStoreRequestAccessCompletionHandler)completion { Stop(__func__); }
- (void)requestWriteOnlyAccessToEventsWithCompletion:(nonnull EKEventStoreRequestAccessCompletionHandler)completion { Stop(__func__); }
- (void)requestFullAccessToRemindersWithCompletion:(nonnull EKEventStoreRequestAccessCompletionHandler)completion { Stop(__func__); }
- (void)requestAccessToEntityType:(EKEntityType)entityType completion:(nonnull EKEventStoreRequestAccessCompletionHandler)completion { Stop(__func__); }
- (NSString *)eventStoreIdentifier { Stop(__func__); }
- (NSArray<EKSource *> *)delegateSources { Stop(__func__); }
- (NSArray<EKSource *> *)sources { Stop(__func__); }
- (nullable EKSource *)sourceWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull NSArray<EKCalendar *> *)calendarsForEntityType:(EKEntityType)entityType { Stop(__func__); }
- (EKCalendar *)defaultCalendarForNewEvents { Stop(__func__); }
- (nullable EKCalendar *)defaultCalendarForNewReminders { Stop(__func__); }
- (nullable EKCalendar *)calendarWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (BOOL)saveCalendar:(nonnull EKCalendar *)calendar commit:(BOOL)commit error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)removeCalendar:(nonnull EKCalendar *)calendar commit:(BOOL)commit error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable EKCalendarItem *)calendarItemWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull NSArray<EKCalendarItem *> *)calendarItemsWithExternalIdentifier:(nonnull NSString *)externalIdentifier { Stop(__func__); }
- (BOOL)saveEvent:(nonnull EKEvent *)event span:(EKSpan)span error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)removeEvent:(nonnull EKEvent *)event span:(EKSpan)span error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)saveEvent:(nonnull EKEvent *)event span:(EKSpan)span commit:(BOOL)commit error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)removeEvent:(nonnull EKEvent *)event span:(EKSpan)span commit:(BOOL)commit error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable EKEvent *)eventWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull NSArray<EKEvent *> *)eventsMatchingPredicate:(nonnull NSPredicate *)predicate { Stop(__func__); }
- (void)enumerateEventsMatchingPredicate:(nonnull NSPredicate *)predicate usingBlock:(nonnull EKEventSearchCallback)block { Stop(__func__); }
- (nonnull NSPredicate *)predicateForEventsWithStartDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate calendars:(nullable NSArray<EKCalendar *> *)calendars { Stop(__func__); }
- (BOOL)saveReminder:(nonnull EKReminder *)reminder commit:(BOOL)commit error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)removeReminder:(nonnull EKReminder *)reminder commit:(BOOL)commit error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull id)fetchRemindersMatchingPredicate:(nonnull NSPredicate *)predicate completion:(nonnull void (^)(NSArray<EKReminder *> * _Nullable))completion { Stop(__func__); }
- (void)cancelFetchRequest:(nonnull id)fetchIdentifier { Stop(__func__); }
- (nonnull NSPredicate *)predicateForRemindersInCalendars:(nullable NSArray<EKCalendar *> *)calendars { Stop(__func__); }
- (nonnull NSPredicate *)predicateForIncompleteRemindersWithDueDateStarting:(nullable NSDate *)startDate ending:(nullable NSDate *)endDate calendars:(nullable NSArray<EKCalendar *> *)calendars { Stop(__func__); }
- (nonnull NSPredicate *)predicateForCompletedRemindersWithCompletionDateStarting:(nullable NSDate *)startDate ending:(nullable NSDate *)endDate calendars:(nullable NSArray<EKCalendar *> *)calendars { Stop(__func__); }
- (BOOL)commit:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)reset { Stop(__func__); }
- (void)refreshSourcesIfNecessary { Stop(__func__); }
@end

@implementation EKObject
- (BOOL)hasChanges { Stop(__func__); }
- (BOOL)isNew { Stop(__func__); }
- (void)reset { Stop(__func__); }
- (void)rollback { Stop(__func__); }
- (BOOL)refresh { Stop(__func__); }
@end

@implementation EKParticipant
- (NSURL *)URL { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (EKParticipantStatus)participantStatus { Stop(__func__); }
- (EKParticipantRole)participantRole { Stop(__func__); }
- (EKParticipantType)participantType { Stop(__func__); }
- (BOOL)isCurrentUser { Stop(__func__); }
- (NSPredicate *)contactPredicate { Stop(__func__); }
- (nullable ABPerson *)ABPersonInAddressBook:(nonnull ABAddressBook *)addressBook { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation EKRecurrenceDayOfWeek
+ (nonnull instancetype)dayOfWeek:(EKWeekday)dayOfTheWeek { Stop(__func__); }
+ (nonnull instancetype)dayOfWeek:(EKWeekday)dayOfTheWeek weekNumber:(NSInteger)weekNumber { Stop(__func__); }
- (nonnull id)initWithDayOfTheWeek:(EKWeekday)dayOfTheWeek weekNumber:(NSInteger)weekNumber { Stop(__func__); }
- (EKWeekday)dayOfTheWeek { Stop(__func__); }
- (NSInteger)weekNumber { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation EKRecurrenceEnd
+ (nonnull instancetype)recurrenceEndWithEndDate:(nonnull NSDate *)endDate { Stop(__func__); }
+ (nonnull instancetype)recurrenceEndWithOccurrenceCount:(NSUInteger)occurrenceCount { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (NSUInteger)occurrenceCount { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation EKRecurrenceRule
- (nonnull instancetype)initRecurrenceWithFrequency:(EKRecurrenceFrequency)type interval:(NSInteger)interval end:(nullable EKRecurrenceEnd *)end { Stop(__func__); }
- (nonnull instancetype)initRecurrenceWithFrequency:(EKRecurrenceFrequency)type interval:(NSInteger)interval daysOfTheWeek:(nullable NSArray<EKRecurrenceDayOfWeek *> *)days daysOfTheMonth:(nullable NSArray<NSNumber *> *)monthDays monthsOfTheYear:(nullable NSArray<NSNumber *> *)months weeksOfTheYear:(nullable NSArray<NSNumber *> *)weeksOfTheYear daysOfTheYear:(nullable NSArray<NSNumber *> *)daysOfTheYear setPositions:(nullable NSArray<NSNumber *> *)setPositions end:(nullable EKRecurrenceEnd *)end { Stop(__func__); }
- (NSString *)calendarIdentifier { Stop(__func__); }
- (EKRecurrenceEnd *)recurrenceEnd { Stop(__func__); }
- (void)setRecurrenceEnd:(EKRecurrenceEnd *)value { Stop(__func__); }
- (EKRecurrenceFrequency)frequency { Stop(__func__); }
- (NSInteger)interval { Stop(__func__); }
- (NSInteger)firstDayOfTheWeek { Stop(__func__); }
- (NSArray<EKRecurrenceDayOfWeek *> *)daysOfTheWeek { Stop(__func__); }
- (NSArray<NSNumber *> *)daysOfTheMonth { Stop(__func__); }
- (NSArray<NSNumber *> *)daysOfTheYear { Stop(__func__); }
- (NSArray<NSNumber *> *)weeksOfTheYear { Stop(__func__); }
- (NSArray<NSNumber *> *)monthsOfTheYear { Stop(__func__); }
- (NSArray<NSNumber *> *)setPositions { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation EKReminder
+ (nonnull EKReminder *)reminderWithEventStore:(nonnull EKEventStore *)eventStore { Stop(__func__); }
- (NSDateComponents *)startDateComponents { Stop(__func__); }
- (void)setStartDateComponents:(NSDateComponents *)value { Stop(__func__); }
- (NSDateComponents *)dueDateComponents { Stop(__func__); }
- (void)setDueDateComponents:(NSDateComponents *)value { Stop(__func__); }
- (BOOL)isCompleted { Stop(__func__); }
- (void)setCompleted:(BOOL)value { Stop(__func__); }
- (NSDate *)completionDate { Stop(__func__); }
- (void)setCompletionDate:(NSDate *)value { Stop(__func__); }
- (NSUInteger)priority { Stop(__func__); }
- (void)setPriority:(NSUInteger)value { Stop(__func__); }
@end

@implementation EKSource
- (NSString *)sourceIdentifier { Stop(__func__); }
- (EKSourceType)sourceType { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (nonnull NSSet<EKCalendar *> *)calendarsForEntityType:(EKEntityType)entityType { Stop(__func__); }
- (BOOL)isDelegate { Stop(__func__); }
@end

@implementation EKStructuredLocation
+ (nonnull instancetype)locationWithTitle:(nonnull NSString *)title { Stop(__func__); }
+ (nonnull instancetype)locationWithMapItem:(nonnull MKMapItem *)mapItem { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (CLLocation *)geoLocation { Stop(__func__); }
- (void)setGeoLocation:(CLLocation *)value { Stop(__func__); }
- (double)radius { Stop(__func__); }
- (void)setRadius:(double)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation EKVirtualConferenceDescriptor
- (nonnull instancetype)initWithTitle:(nullable NSString *)title URLDescriptors:(nonnull NSArray<EKVirtualConferenceURLDescriptor *> *)URLDescriptors conferenceDetails:(nullable NSString *)conferenceDetails { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSArray<EKVirtualConferenceURLDescriptor *> *)URLDescriptors { Stop(__func__); }
- (NSString *)conferenceDetails { Stop(__func__); }
@end

@implementation EKVirtualConferenceProvider
- (void)fetchAvailableRoomTypesWithCompletionHandler:(nonnull void (^)(NSArray<EKVirtualConferenceRoomTypeDescriptor *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchVirtualConferenceForIdentifier:(nonnull EKVirtualConferenceRoomTypeIdentifier)identifier completionHandler:(nonnull void (^)(EKVirtualConferenceDescriptor * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)beginRequestWithExtensionContext:(nonnull NSExtensionContext *)context { Stop(__func__); }
@end

@implementation EKVirtualConferenceRoomTypeDescriptor
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title identifier:(nonnull EKVirtualConferenceRoomTypeIdentifier)identifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (EKVirtualConferenceRoomTypeIdentifier)identifier { Stop(__func__); }
@end

@implementation EKVirtualConferenceURLDescriptor
- (nonnull instancetype)initWithTitle:(nullable NSString *)title URL:(nonnull NSURL *)URL { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
@end
