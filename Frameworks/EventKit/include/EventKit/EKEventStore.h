#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <EventKit/EventKitDefines.h>
#import <EventKit/EKTypes.h>

@class EKCalendar;
@class EKEvent;
@class EKSource;
@class EKReminder;
@class EKCalendarItem;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) EKSpan : NSInteger;
typedef enum EKSpan EKSpan;

enum EKSpan : NSInteger {
    EKSpanThisEvent,
    EKSpanFutureEvents
};
typedef void (^EKEventSearchCallback)(EKEvent * _Nonnull __strong, BOOL * _Nonnull);
@class EKEventStore;
typedef void (^EKEventStoreRequestAccessCompletionHandler)(BOOL, NSError * _Nullable);

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKEventStore : NSObject
+ (EKAuthorizationStatus)authorizationStatusForEntityType:(EKEntityType)entityType API_AVAILABLE(macos(10.9));
- (nonnull id)initWithAccessToEntityTypes:(EKEntityMask)entityTypes API_DEPRECATED("No longer supported.", macos(10.8, 10.9));
- (nonnull id)init API_AVAILABLE(macos(10.9));
- (nonnull instancetype)initWithSources:(nonnull NSArray<EKSource *> *)sources API_AVAILABLE(macos(10.11));
- (void)requestFullAccessToEventsWithCompletion:(nonnull EKEventStoreRequestAccessCompletionHandler)completion API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0));
- (void)requestWriteOnlyAccessToEventsWithCompletion:(nonnull EKEventStoreRequestAccessCompletionHandler)completion API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0));
- (void)requestFullAccessToRemindersWithCompletion:(nonnull EKEventStoreRequestAccessCompletionHandler)completion API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0));
- (void)requestAccessToEntityType:(EKEntityType)entityType completion:(nonnull EKEventStoreRequestAccessCompletionHandler)completion API_DEPRECATED("No longer supported.", ios(6.0, 17.0), macos(10.0, 14.0), watchos(1.0, 10.0));
@property (readonly, nonatomic) NSString * _Nonnull eventStoreIdentifier;
@property (readonly, nonatomic) NSArray<EKSource *> *delegateSources API_AVAILABLE(macos(10.11));
@property (readonly, nonatomic) NSArray<EKSource *> *sources API_AVAILABLE(macos(10.8));
- (nullable EKSource *)sourceWithIdentifier:(nonnull NSString *)identifier API_AVAILABLE(macos(10.8));
@property (readonly, nonatomic) NSArray<EKCalendar *> *calendars API_UNAVAILABLE(macos);
- (nonnull NSArray<EKCalendar *> *)calendarsForEntityType:(EKEntityType)entityType API_AVAILABLE(macos(10.8));
@property (readonly, nonatomic, nullable) EKCalendar *defaultCalendarForNewEvents;
- (nullable EKCalendar *)defaultCalendarForNewReminders API_AVAILABLE(macos(10.8));
- (nullable EKCalendar *)calendarWithIdentifier:(nonnull NSString *)identifier API_AVAILABLE(macos(10.8));
- (BOOL)saveCalendar:(nonnull EKCalendar *)calendar commit:(BOOL)commit error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(watchos);
- (BOOL)removeCalendar:(nonnull EKCalendar *)calendar commit:(BOOL)commit error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(watchos);
- (nullable EKCalendarItem *)calendarItemWithIdentifier:(nonnull NSString *)identifier API_AVAILABLE(macos(10.8));
- (nonnull NSArray<EKCalendarItem *> *)calendarItemsWithExternalIdentifier:(nonnull NSString *)externalIdentifier API_AVAILABLE(macos(10.8));
- (BOOL)saveEvent:(nonnull EKEvent *)event span:(EKSpan)span error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(watchos);
- (BOOL)removeEvent:(nonnull EKEvent *)event span:(EKSpan)span error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(watchos);
- (BOOL)saveEvent:(nonnull EKEvent *)event span:(EKSpan)span commit:(BOOL)commit error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(watchos);
- (BOOL)removeEvent:(nonnull EKEvent *)event span:(EKSpan)span commit:(BOOL)commit error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(watchos);
- (nullable EKEvent *)eventWithIdentifier:(nonnull NSString *)identifier;
- (nonnull NSArray<EKEvent *> *)eventsMatchingPredicate:(nonnull NSPredicate *)predicate;
- (void)enumerateEventsMatchingPredicate:(nonnull NSPredicate *)predicate usingBlock:(nonnull EKEventSearchCallback)block;
- (nonnull NSPredicate *)predicateForEventsWithStartDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate calendars:(nullable NSArray<EKCalendar *> *)calendars;
- (BOOL)saveReminder:(nonnull EKReminder *)reminder commit:(BOOL)commit error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(watchos);
- (BOOL)removeReminder:(nonnull EKReminder *)reminder commit:(BOOL)commit error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(watchos);
- (nonnull id)fetchRemindersMatchingPredicate:(nonnull NSPredicate *)predicate completion:(nonnull void (^)(NSArray<EKReminder *> * _Nullable))completion API_AVAILABLE(macos(10.8));
- (void)cancelFetchRequest:(nonnull id)fetchIdentifier API_AVAILABLE(macos(10.8));
- (nonnull NSPredicate *)predicateForRemindersInCalendars:(nullable NSArray<EKCalendar *> *)calendars API_AVAILABLE(macos(10.8));
- (nonnull NSPredicate *)predicateForIncompleteRemindersWithDueDateStarting:(nullable NSDate *)startDate ending:(nullable NSDate *)endDate calendars:(nullable NSArray<EKCalendar *> *)calendars API_AVAILABLE(macos(10.8));
- (nonnull NSPredicate *)predicateForCompletedRemindersWithCompletionDateStarting:(nullable NSDate *)startDate ending:(nullable NSDate *)endDate calendars:(nullable NSArray<EKCalendar *> *)calendars API_AVAILABLE(macos(10.8));
- (BOOL)commit:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(watchos);
- (void)reset API_AVAILABLE(macos(10.8));
- (void)refreshSourcesIfNecessary API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(watchos);
@end

__attribute__((visibility("default"))) extern NSString *const EKEventStoreChangedNotification API_AVAILABLE(macos(10.8));

#ifdef __cplusplus
}
#endif
